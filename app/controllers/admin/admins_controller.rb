class Admin::AdminsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_business
  before_action :set_admin, only: [ :edit, :update, :destroy, :restore ]

  def new
    @admin = User.new
  end

  def create
    @admin = @business.users.new(admin_params)
    @admin.password = generate_pin
    @admin.role = :admin # Assign admin role directly

    if @admin.save
      send_pin_to_admin
      redirect_to admin_business_dashboard_path(@business), notice: "Admin added successfully!"
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @admin.update(admin_params)
      redirect_to admin_business_dashboard_path(@business), notice: "Admin updated successfully!"
    else
      render :edit
    end
  end

  def destroy
    if @admin.destroy
      redirect_to admin_business_dashboard_path(@business), notice: "Admin soft deleted successfully!"
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Failed to delete admin."
    end
  end

  def restore
    if @admin.restore
      redirect_to admin_business_dashboard_path(@business), notice: "Admin restored successfully!"
    else
      redirect_to admin_business_dashboard_path(@business), alert: "Failed to restore admin."
    end
  end

  private

  def set_admin
    @admin = User.with_deleted.find(params[:id]) # Fetch both soft-deleted and active records
  end

  def set_business
    @business = current_user.business
  end

  def admin_params
    params.require(:user).permit(:full_name, :cell_number)
  end

  def generate_pin
    SecureRandom.random_number(10**4).to_s.rjust(4, "0")
  end

  def send_pin_to_admin
    WhatsappMessageService.new(
      to: @admin.cell_number,
      content_sid: "HXc549e3c66e848f37e2ff39c0ae46dfba", # Replace with your template SID
      variables: {
        "1" => @admin.full_name,
        "2" => @admin.password
      }
    ).send_template_message
  end
end
