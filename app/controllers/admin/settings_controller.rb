class Admin::SettingsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!

  def edit
    @business = current_user.business
    @grade_prices = @business.grade_prices.order(:grade)
    @grade_price = @business.grade_prices.build
  end

  def update
    @business = current_user.business
    if @business.update(business_params)
      redirect_to edit_admin_settings_path, notice: "Settings saved."
    else
      render :edit
    end
  end

  private

  def business_params
    params.require(:business).permit(:name, :owner_name, :phone, :email, :banking_details, :logo)
  end

  def ensure_admin!
    redirect_to root_path, alert: "Unauthorized" unless current_user.admin?
  end
end
