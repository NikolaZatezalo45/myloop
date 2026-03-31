class Admin::AssignmentsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_business

  def index
    # Query for employees and preload clients and assignments
    @employees = @business.users
    .where(role: :employee)
    .includes(:employees_clients, :clients)
    .left_joins(:employees_clients) # Include employees without clients
    .group("users.id")              # Group by user
    .order("MAX(employees_clients.updated_at) DESC NULLS LAST")

    # Query for clients
    @clients = @business.users
                        .where(role: :client)
  end

  def create
    # Find employee and client by role and ID
    employee = @business.users.find_by(role: :employee, id: params[:employee_id])
    client = @business.users.find_by(role: :client, id: params[:client_id])

    if employee && client
      # Create the many-to-many relationship
      EmployeesClient.find_or_create_by!(employee: employee, client: client)
      redirect_to admin_business_assignments_path(@business), notice: "#{client.full_name} has been assigned to #{employee.full_name}."
    else
      redirect_to admin_business_assignments_path(@business), alert: "Invalid employee or client selection."
    end
  end

  def destroy
    # Find assignment by ID
    assignment = EmployeesClient.find_by(id: params[:id])

    if assignment
      assignment.destroy
      redirect_to admin_business_assignments_path(@business), notice: "#{assignment.client.full_name} has been unlinked from #{assignment.employee.full_name}."
    else
      redirect_to admin_business_assignments_path(@business), alert: "Assignment not found."
    end
  end

  private

  def set_business
    @business = Business.find(params[:business_id])
  end
end
