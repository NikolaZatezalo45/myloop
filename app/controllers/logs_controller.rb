require "csv"
class LogsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_filters, only: :index

  def index
    # Fetch clients for the current user's business
    @clients = current_user.clients.where(role: :client)

    # Paginate logs with filters applied
    @pagy, @logs = pagy(apply_filters(policy_scope(Log).order(created_at: :desc)), limit: 10)

    # Respond to CSV format
    respond_to do |format|
      format.html
      format.csv { send_csv }
    end
  end

  def create
    client = current_user.clients.where(role: :client).find_by(id: params[:client_id])

    unless client
      redirect_to root_path, alert: "Client not found. Please select a valid client." and return
    end

    if params[:subject].blank?
      redirect_to root_path(selected_client_id: params[:client_id]), alert: "Please select a subject before clocking in." and return
    end

    @log = current_user.logs.build(clock_in: Time.current, client: client, subject: params[:subject])

    if @log.save
      redirect_to root_path, notice: "Clocked in successfully with client #{client.full_name}!"
    else
      redirect_to root_path, alert: @log.errors.full_messages.to_sentence
    end
  end

  def update
    @log = current_user.logs.find_by(clock_out: nil)

    if @log.update(clock_out: Time.current)
      send_supervisor_confirmation(@log) if @log.client.supervisor_cell_number.present?
      redirect_to root_path, notice: "Clocked out successfully!"
    else
      redirect_to root_path, alert: @log.errors.full_messages.to_sentence
    end
  end

  private

    # Strong params for logs
    def log_params
      params.require(:log).permit(:clock_in, :clock_out, :user_id, :client_id, :confirmed_by_supervisor)
    end

    # Safely fetch filter params
    def filter_params
      params.permit(:start_date, :end_date, :client_id, :confirmed_by_supervisor)
    end

    # Apply filters to logs
    def apply_filters(logs)
      logs = logs.where(clock_in: @start_date..@end_date) if @start_date && @end_date
      logs = logs.where(client_id: @client_id) if @client_id.present?

      unless params[:confirmed_by_supervisor].blank?
        confirmed_value = case params[:confirmed_by_supervisor]
        when "true" then true
        when "false" then false
        when "nil" then nil
        end
        logs = logs.where(confirmed_by_supervisor: confirmed_value)
      end

      logs
    end

    # Set filters as instance variables for use in views and filtering
    def set_filters
      @start_date = filter_params[:start_date].present? ? Date.parse(filter_params[:start_date]) : nil
      @end_date = filter_params[:end_date].present? ? Date.parse(filter_params[:end_date]).end_of_day : nil
      @client_id = filter_params[:client_id]
    end

    # Send logs as CSV
    def send_csv
      filtered_logs = apply_filters(policy_scope(Log).order(created_at: :desc))

      csv_data = CSV.generate(headers: true) do |csv|
        csv << %w[full_name client clock_in clock_out status] # CSV header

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
