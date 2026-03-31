class Admin::DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :set_business

  def index
    if params[:view] == "deleted"
      @deleted = true
      # Fetch soft-deleted users
      @admins = @business.users.only_deleted.where(role: :admin)
      @employees = @business.users.only_deleted.where(role: :employee)
      @clients = @business.users.only_deleted.where(role: :client)
    else
      @deleted = false
      # Fetch active users
      @admins = @business.users.where(role: :admin).where.not(id: current_user.id)
      @employees = @business.users.where(role: :employee).includes(:clients)
      @clients = @business.users.where(role: :client)
    end
  end

  def update
    employee = @business.users.find_by(role: :employee, id: params[:employee_id])
    client   = @business.users.find_by(role: :client, id: params[:client_id])

    if employee && client
      # Create the many-to-many relationship
      EmployeesClient.find_or_create_by!(employee: employee, client: client)
      redirect_to admin_business_dashboard_path(@business), notice: "#{client.full_name} has been assigned to #{employee.full_name}."
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Invalid employee or client selection."
    end
  end

  def destroy
    employee = @business.users.find_by(role: :employee, id: params[:employee_id])
    client = @business.users.find_by(role: :client, id: params[:client_id])

    if employee && client
      # Remove the many-to-many relationship
      relationship = EmployeesClient.find_by(employee: employee, client: client)
      if relationship
        relationship.destroy
        redirect_to admin_business_dashboard_path(@business), notice: "#{client.full_name} has been unlinked from #{employee.full_name}."
      else
        redirect_to admin_business_dashboard_path(@business), alert: "The client is not linked to the employee."
      end
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Invalid employee or client selection."
    end
  end

  def restore
    user = @business.users.only_deleted.find(params[:id])
    if user.restore
      redirect_to admin_business_dashboard_path(@business, view: "deleted"), notice: "#{user.full_name} has been restored successfully!"
    else
      redirect_to admin_business_dashboard_path(@business, view: "deleted"), alert: "Failed to restore #{user.full_name}."
    end
  end

  private

  def set_business
    @business = Business.includes(:users).find(params[:business_id])
  end
end
