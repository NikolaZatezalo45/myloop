class Client::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :authorize_policy_scope, only: [ :index ]

  def index
    # Fetch logs directly associated with the current client
    @pagy, @logs = pagy(
      apply_filters(policy_scope(Log).order(created_at: :desc)),
      limit: 10
    )

    respond_to do |format|
      format.html
      format.csv { send_csv }
    end
  end

  private

  def apply_filters(scope)
    scope = scope.where("clock_in >= ?", params[:start_date]) if params[:start_date].present?
    scope = scope.where("clock_out <= ?", params[:end_date]) if params[:end_date].present?
    scope = scope.where(confirmed_by_supervisor: params[:confirmed_by_supervisor]) if params[:confirmed_by_supervisor].present?
    scope
  end

  def send_csv
    headers = %w[Employee Clock_In Clock_Out Status]
    csv_data = CSV.generate(headers: true) do |csv|
      csv << headers
      @logs.each do |log|
        csv << [
          log.employee&.full_name || "N/A",
          log.clock_in.strftime("%d %b %Y, %H:%M"),
          log.clock_out ? log.clock_out.strftime("%d %b %Y, %H:%M") : "Currently Clocked In",
          log.confirmed_by_supervisor.nil? ? "Pending" : (log.confirmed_by_supervisor ? "Confirmed" : "Denied")
        ]
      end
    end
    send_data csv_data, filename: "logs-#{Date.today}.csv"
  end

  def authorize_policy_scope
    authorize :client, :index?
  end
end
