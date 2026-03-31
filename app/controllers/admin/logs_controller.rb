require "csv"

class Admin::LogsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!
  before_action :set_filters, only: :index
  before_action :load_employees_and_clients, only: %i[index new]

  def index
    # Paginate logs with filters applied
    @pagy, @logs = pagy(apply_filters(policy_scope(Log).order(created_at: :desc)), limit: 10)

    # Respond to CSV format
    respond_to do |format|
      format.html
      format.csv { send_csv }
    end
  end

  def new
    @log = Log.new
  end

  def create
    @log = Log.new(log_params)
    if @log.save
      send_supervisor_confirmation(@log) if @log.send_whatsapp == "true" && @log.client.supervisor_cell_number.present?

      redirect_to admin_logs_path, notice: "Log created successfully!"
    else
      flash.now[:alert] = @log.errors.full_messages.to_sentence
      load_employees_and_clients
      render :new
    end
  end

  def edit
    @log = find_log
  end

  def update
    @log = find_log

    unless @log.confirmed_by_supervisor.nil?
      flash[:alert] = "This log has already been answered by the supervisor and cannot be modified or resent."
      redirect_to admin_logs_path and return
    end

    if @log.update(log_params)
      send_supervisor_confirmation(@log) if @log.send_whatsapp == "true" && @log.client.supervisor_cell_number.present?

      redirect_to admin_logs_path, notice: "Log updated successfully!"
    else
      flash.now[:alert] = @log.errors.full_messages.to_sentence
      render :edit
    end
  end

  def destroy
    find_log.destroy
    redirect_to admin_logs_path, notice: "Log deleted successfully!"
  end

  private

  def log_params
    params.require(:log).permit(:clock_in, :clock_out, :user_id, :client_id, :confirmed_by_supervisor, :send_whatsapp, :subject)
  end

  def filter_params
    params.permit(:start_date, :end_date, :employee_id, :client_id, :confirmation_status)
  end

  def apply_filters(logs)
    logs = logs.where(clock_in: @start_date..@end_date) if @start_date && @end_date
    logs = logs.where(user_id: @employee_id) if @employee_id.present?
    logs = logs.where(client_id: @client_id) if @client_id.present?

    if params[:confirmed_by_supervisor].present?
      confirmed_value = case params[:confirmed_by_supervisor]
      when "true" then true
      when "false" then false
      when "nil" then nil
      end
      logs = logs.where(confirmed_by_supervisor: confirmed_value)
    end

    logs
  end

  def set_filters
    @start_date = filter_params[:start_date].present? ? Date.parse(filter_params[:start_date]) : nil
    @end_date = filter_params[:end_date].present? ? Date.parse(filter_params[:end_date]).end_of_day : nil
    @employee_id = filter_params[:employee_id]
    @client_id = filter_params[:client_id]
  end

  def load_employees_and_clients
    @employees ||= fetch_employees
    @clients ||= fetch_clients
  end

  def fetch_employees
    current_user.business.users.with_deleted.where(role: :employee)
  end

  def fetch_clients
    current_user.business.users.with_deleted.where(role: :client)
  end

  def find_log
    Log.find(params[:id])
  end

  def ensure_admin!
    redirect_to root_path, alert: "Unauthorized access" unless current_user.admin?
  end

  def send_csv
    filtered_logs = apply_filters(policy_scope(Log).order(created_at: :desc))

    csv_data = CSV.generate(headers: true) do |csv|
      csv << %w[full_name client clock_in clock_out status]

      filtered_logs.each do |log|
        csv << [
          log.user.full_name,
          log.client&.full_name || "N/A",
          log.clock_in.in_time_zone("Pretoria").strftime("%d %b %Y, %H:%M"),
          log.clock_out ? log.clock_out.in_time_zone("Pretoria").strftime("%d %b %Y, %H:%M") : "Currently Clocked In",
          log.confirmed_by_supervisor.nil? ? "Pending" : (log.confirmed_by_supervisor ? "Confirmed" : "Denied")
        ]
      end
    end

    send_data csv_data, filename: "logs-#{Date.today}.csv"
  end

  def send_supervisor_confirmation(log)
    supervisor_number = log.client.supervisor_cell_number || log.client.cell_number

    WhatsappMessageService.new(
      to: supervisor_number,
      content_sid: "HXac40c86060b5ce5bd6519b5d07cc2583",
      variables: {
        "1" => log.user.full_name,
        "2" => log.client.full_name,
        "3" => log.clock_in.in_time_zone("Pretoria").strftime("%d %b %Y, %H:%M"),
        "4" => log.clock_out.in_time_zone("Pretoria").strftime("%d %b %Y, %H:%M"),
        "5" => log.confirmation_token
      }
    ).send_template_message
  end
end
