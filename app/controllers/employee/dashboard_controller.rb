# app/controllers/employee/dashboard_controller.rb
class Employee::DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    # Fetch the current employee's logs
    @logs = policy_scope(Log).order(created_at: :desc)

    # Find the most recent log that is not clocked out
    @recent_log = @logs.find { |log| log.clock_out.nil? }

    # Fetch only clients assigned to the current employee
    @clients = current_user.clients.where(role: :client)
  end
end
