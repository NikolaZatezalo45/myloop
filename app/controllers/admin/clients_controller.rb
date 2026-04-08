class Admin::ClientsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_business
  before_action :ensure_admin_user
  before_action :set_client, only: [ :edit, :update, :destroy, :restore ]

  def new
    @client = @business.users.build
  end

  def create
    @client = @business.users.build(client_params)
    @client.password = generate_pin
    @client.role = :client # Assign client role directly

    if @client.save
      send_pin_to_client
      redirect_to admin_business_dashboard_path(@business), notice: "Student added successfully!"
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @client.update(client_params)
      redirect_to admin_business_dashboard_path(@business), notice: "Student updated successfully!"
    else
      render :edit
    end
  end

  def destroy
    if @client.destroy # Soft delete the client
      EmployeesClient.where(client_id: @client.id).destroy_all
      redirect_to admin_business_dashboard_path(@business), notice: "Student deleted successfully!"
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Failed to delete the student."
    end
  end

  def restore
    if @client.restore
      redirect_to admin_business_dashboard_path(@business), notice: "Student restored successfully!"
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Failed to restore the student."
    end
  end

  private

  def set_business
    @business = current_user.business
  end

  def ensure_admin_user
    unless current_user.admin?
      redirect_to authenticated_root_path, alert: "Unauthorized access"
    end
  end

  def set_client
    @client = @business.users.with_deleted.find(params[:id]) # Include deleted records
  end

  def client_params
    params.require(:user).permit(:full_name, :cell_number, :supervisor_cell_number, :grade, :parent_email)
  end

  def generate_pin
    SecureRandom.random_number(10**4).to_s.rjust(4, "0")
  end

  def send_pin_to_client
    WhatsappMessageService.new(
      to: @client.cell_number,
      content_sid: "HXc549e3c66e848f37e2ff39c0ae46dfba", # Replace with your template SID
      variables: {
        "1" => @client.full_name,
        "2" => @client.password
      }
    ).send_template_message
  end
end
