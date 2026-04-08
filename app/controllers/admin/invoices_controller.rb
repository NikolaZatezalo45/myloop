class Admin::InvoicesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!

  def index
    scope = Invoice.includes(:client)
                   .where(business_id: current_user.business_id)

    scope = scope.search_query(params[:q])                        if params[:q].present?
    scope = scope.by_payment_status(params[:payment_status])      if params[:payment_status].present?
    scope = scope.by_send_status(params[:send_status])            if params[:send_status].present?
    scope = scope.from_date(Date.parse(params[:from_date]))       if params[:from_date].present?
    scope = scope.to_date(Date.parse(params[:to_date]))           if params[:to_date].present?

    @pagy, @invoices = pagy(scope.order(updated_at: :desc), limit: 20)
  end

  def new
    @invoice_date   = Date.today
    @invoice_number = Invoice.next_number(current_user.business_id)
    @clients        = fetch_clients
  end

  def preview
    @clients  = fetch_clients
    ip        = preview_params
    client_ids = Array(ip[:client_ids]).reject(&:blank?)

    if client_ids.empty? || ip[:from_date].blank? || ip[:to_date].blank?
      flash.now[:alert] = "Please select at least one student and a date range."
      @invoice_date   = ip[:invoice_date]
      @invoice_number = ip[:invoice_number]
      render :new and return
    end

    from  = Date.parse(ip[:from_date])
    to    = Date.parse(ip[:to_date]).end_of_day

    paid_log_ids = InvoiceLog.joins(:invoice)
                             .where(invoices: { payment_status: :paid })
                             .pluck(:log_id)

    @logs = Log.where(client_id: client_ids)
               .where(clock_in: from..to)
               .where.not(clock_out: nil)
               .where.not(id: paid_log_ids)
               .order(:clock_in)
               .includes(:user, :client)

    if @logs.empty?
      flash.now[:alert] = "No completed sessions found for those students in that date range."
      @invoice_date   = ip[:invoice_date]
      @invoice_number = ip[:invoice_number]
      render :new and return
    end

    grade_prices = GradePrice.where(business_id: current_user.business_id).index_by(&:grade)
    @grade_defaults = @logs.each_with_object({}) do |log, h|
      grade = log.client&.grade
      h[log.id] = grade_prices[grade]&.price
    end

    @invoice = Invoice.new(
      invoice_number: ip[:invoice_number],
      invoice_date:   ip[:invoice_date],
      bill_to:        ip[:bill_to]
    )
  end

  def create
    included_ids    = (params[:include_log] || {}).keys
    log_amounts     = (params[:logs].to_unsafe_h rescue {}).slice(*included_ids)
    @entered_amounts = log_amounts.transform_values { |d| d["amount"] }

    if log_amounts.empty?
      redirect_to new_admin_invoice_path, alert: "No sessions were included."
      return
    end

    @invoice = Invoice.new(
      invoice_number: invoice_params[:invoice_number],
      invoice_date:   invoice_params[:invoice_date],
      bill_to:        invoice_params[:bill_to],
      business_id:    current_user.business_id
    )

    @logs = Log.where(id: log_amounts.keys).order(:clock_in).includes(:user, :client)

    if (bad = @logs.find { |l| @entered_amounts[l.id.to_s].to_f <= 0 })
      flash.now[:alert] = "Amount for #{bad.clock_in.to_date.strftime('%d %b %Y')} must be greater than R0."
      render :preview and return
    end

    ActiveRecord::Base.transaction do
      @invoice.save!
      @logs.each do |log|
        amount = @entered_amounts[log.id.to_s]
        log.update!(amount: amount)
        @invoice.invoice_logs.create!(log: log, amount: amount)
      end
    end

    redirect_to admin_invoice_path(@invoice), notice: "Invoice #{@invoice.invoice_number} created."
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.message
    render :preview
  end

  def show
    @invoice = Invoice.includes(:client, invoice_logs: { log: [:user, :client] }).find(params[:id])
    response.headers["Cache-Control"] = "no-store"
  end

  def edit
    @invoice = Invoice.includes(invoice_logs: { log: [ :user, :client ] }).find(params[:id])
  end

  def update
    @invoice = Invoice.includes(invoice_logs: :log).find(params[:id])

    ActiveRecord::Base.transaction do
      @invoice.update!(
        invoice_number:   invoice_params[:invoice_number],
        invoice_date:     invoice_params[:invoice_date],
        bill_to:          invoice_params[:bill_to],
        send_status:      invoice_params[:send_status],
        payment_status:   invoice_params[:payment_status],
        amount_outstanding: invoice_params[:amount_outstanding].presence
      )

      (params[:logs] || {}).each do |log_id, data|
        il = @invoice.invoice_logs.find { |il| il.log_id.to_s == log_id.to_s }
        next unless il

        il.update!(amount: data[:amount]) if data[:amount].present?
        il.log.update!(subject: data[:subject]) if data[:subject]
      end
    end

    redirect_to admin_invoice_path(@invoice), notice: "Invoice updated."
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.message
    render :edit
  end

  def download
    @invoice = Invoice.includes(:client, :business, invoice_logs: { log: [ :user, :client ] }).find(params[:id])
    pdf = InvoicePdfService.new(@invoice).render
    send_data pdf,
              filename: "#{@invoice.invoice_number}.pdf",
              type: "application/pdf",
              disposition: "inline"
  end

  def send_email
    @invoice = Invoice.includes(:business, invoice_logs: { log: [ :user, :client ] }).find(params[:id])
    recipient = params[:recipient_email].to_s.strip

    if recipient.blank?
      redirect_to admin_invoice_path(@invoice), alert: "Please enter an email address." and return
    end

    InvoiceMailer.send_invoice(@invoice, recipient).deliver_now
    new_status = @invoice.sent_via_whatsapp? ? :sent : :sent_via_email
    @invoice.update!(send_status: new_status)
    redirect_to admin_invoice_path(@invoice), notice: "Invoice emailed to #{recipient}."
  rescue => e
    Rails.logger.error "Email invoice send failed: #{e.message}"
    redirect_to admin_invoice_path(@invoice), alert: "Could not send: #{e.message}"
  end

  def send_whatsapp
    @invoice     = Invoice.includes(:business, invoice_logs: { log: [ :user, :client ] }).find(params[:id])
    to_number    = params[:recipient_phone].to_s.strip

    if to_number.blank?
      redirect_to admin_invoice_path(@invoice), alert: "Please enter a phone number." and return
    end

    InvoiceWhatsappService.new(@invoice, to_number).send_invoice
    @invoice.update!(send_status: :sent_via_whatsapp) if @invoice.ready?
    redirect_to admin_invoice_path(@invoice), notice: "Invoice sent to #{to_number} on WhatsApp."
  rescue => e
    Rails.logger.error "WhatsApp invoice send failed: #{e.message}"
    redirect_to admin_invoice_path(@invoice), alert: "Could not send: #{e.message}"
  end

  def destroy
    @invoice = Invoice.find(params[:id])
    @invoice.destroy!
    redirect_to admin_invoices_path, notice: "Invoice #{@invoice.invoice_number} deleted."
  end

  def mark_as_paid
    @invoice = Invoice.find(params[:id])
    @invoice.update!(payment_status: :paid, amount_outstanding: nil)
    redirect_to admin_invoices_path, notice: "Invoice #{@invoice.invoice_number} marked as paid."
  end

  def mark_as_partially_paid
    @invoice = Invoice.find(params[:id])
    @invoice.update!(payment_status: :partially_paid,
                     amount_outstanding: params[:amount_outstanding].presence)
    redirect_to admin_invoices_path, notice: "Invoice #{@invoice.invoice_number} marked as partially paid."
  end

  # ── Add sessions to existing invoice ────────────────────────────────────────

  def add_sessions
    @invoice = Invoice.find(params[:id])
    @clients = fetch_clients
  end

  def preview_add_sessions
    @invoice   = Invoice.find(params[:id])
    @clients   = fetch_clients
    ip         = add_sessions_params
    client_ids = Array(ip[:client_ids]).reject(&:blank?)

    if client_ids.empty? || ip[:from_date].blank? || ip[:to_date].blank?
      flash.now[:alert] = "Please select at least one student and a date range."
      render :add_sessions and return
    end

    from = Date.parse(ip[:from_date])
    to   = Date.parse(ip[:to_date]).end_of_day

    existing_log_ids = @invoice.invoice_logs.map(&:log_id)
    paid_log_ids = InvoiceLog.joins(:invoice)
                             .where(invoices: { payment_status: :paid })
                             .pluck(:log_id)

    @logs = Log.where(client_id: client_ids)
               .where(clock_in: from..to)
               .where.not(clock_out: nil)
               .where.not(id: existing_log_ids + paid_log_ids)
               .order(:clock_in)
               .includes(:user, :client)

    if @logs.empty?
      flash.now[:alert] = "No new sessions found. They may already be on this invoice."
      render :add_sessions and return
    end

    grade_prices = GradePrice.where(business_id: current_user.business_id).index_by(&:grade)
    @grade_defaults = @logs.each_with_object({}) do |log, h|
      grade = log.client&.grade
      h[log.id] = grade_prices[grade]&.price
    end
  end

  def append_sessions
    @invoice     = Invoice.find(params[:id])
    @clients     = fetch_clients
    included_ids = (params[:include_log] || {}).keys
    log_amounts  = (params[:logs].to_unsafe_h rescue {}).slice(*included_ids)
    @entered_amounts = log_amounts.transform_values { |d| d["amount"] }

    if log_amounts.empty?
      redirect_to admin_invoice_path(@invoice), alert: "No sessions selected."
      return
    end

    @logs = Log.where(id: log_amounts.keys).order(:clock_in).includes(:user, :client)

    if (bad = @logs.find { |l| @entered_amounts[l.id.to_s].to_f <= 0 })
      flash.now[:alert] = "Amount for #{bad.clock_in.to_date.strftime('%d %b %Y')} must be greater than R0."
      render :preview_add_sessions and return
    end

    ActiveRecord::Base.transaction do
      @logs.each do |log|
        amount = @entered_amounts[log.id.to_s].presence
        raise ActiveRecord::RecordInvalid, "Missing amount for session on #{log.clock_in.to_date}" if amount.blank?

        log.update!(amount: amount)
        @invoice.invoice_logs.create!(log: log, amount: amount)
      end
    end

    redirect_to admin_invoice_path(@invoice), notice: "Sessions added to #{@invoice.invoice_number}."
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = e.message
    render :preview_add_sessions
  end

  private

  def invoice_params
    params.require(:invoice).permit(:invoice_number, :invoice_date, :bill_to, :client_id,
                                    :send_status, :payment_status, :amount_outstanding)
  end

  def preview_params
    params.require(:invoice).permit(:invoice_number, :invoice_date, :bill_to, :from_date, :to_date, client_ids: [])
  end

  def add_sessions_params
    params.require(:add_sessions).permit(:from_date, :to_date, client_ids: [])
  end

  def fetch_clients
    current_user.business.users.where(role: :client).order(:full_name)
  end

  def ensure_admin!
    redirect_to root_path, alert: "Unauthorized" unless current_user.admin?
  end
end
