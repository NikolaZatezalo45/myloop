class BusinessesController < ApplicationController
  before_action :authenticate_user!

  def new
    @business = Business.new
  end

  def create
    @business = Business.new(business_params)
    if @business.save
      # Set the current user as the admin of the business
      current_user.update_column(:business_id, @business.id)

      # Redirect to the admin business dashboard
      redirect_to admin_business_dashboard_path(@business), notice: "Business successfully registered!"
    else
      render :new
    end
  end

  private

  def business_params
    params.require(:business).permit(:name)
  end
end
