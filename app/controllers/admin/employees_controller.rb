class Admin::EmployeesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_business
  before_action :set_employee, only: [ :edit, :update, :destroy, :restore ]

  def new
    @employee = User.new
  end

  def create
    @employee = @business.users.new(employee_params)
    @employee.password = generate_pin
    @employee.role = :employee # Assign employee role directly

    if @employee.save
      send_pin_to_employee
      redirect_to admin_business_dashboard_path(@business), notice: "Employee added successfully!"
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @employee.update(employee_params)
      redirect_to admin_business_dashboard_path(@business), notice: "Employee updated successfully!"
    else
      render :edit
    end
  end

  def destroy
    if @employee.destroy # Soft delete the employee
      EmployeesClient.where(employee_id: @employee.id).destroy_all
      redirect_to admin_business_dashboard_path(@business), notice: "Employee deleted successfully!"
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Failed to delete the employee."
    end
  end

  def restore
    if @employee.restore # Restore the soft-deleted employee
      redirect_to admin_business_dashboard_path(@business), notice: "Employee restored successfully!"
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Failed to restore the employee."
    end
  end

  private

  def set_employee
    @employee = @business.users.with_deleted.find(params[:id]) # Include soft-deleted records
  end

  def set_business
    @business = current_user.business
  end

  def employee_params
    params.require(:user).permit(:full_name, :cell_number, subjects: [])
  end

  def generate_pin
    SecureRandom.random_number(10**4).to_s.rjust(4, "0")
  end

  def send_pin_to_employee
    WhatsappMessageService.new(
      to: @employee.cell_number,
      content_sid: "HXc549e3c66e848f37e2ff39c0ae46dfba", # Replace with your template SID
      variables: {
        "1" => @employee.full_name,
        "2" => @employee.password
      }
    ).send_template_message
  end
end
