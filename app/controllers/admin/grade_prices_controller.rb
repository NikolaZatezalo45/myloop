class Admin::GradePricesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!
  before_action :set_grade_price, only: [ :edit, :update, :destroy ]

  def index
    @grade_prices = current_user.business.grade_prices.order(:grade)
    @existing_grades = @grade_prices.pluck(:grade)
    @available_grades = (1..12).to_a - @existing_grades
  end

  def new
    @grade_price = current_user.business.grade_prices.build
  end

  def create
    @grade_price = current_user.business.grade_prices.build(grade_price_params)

    if @grade_price.save
      redirect_to edit_admin_settings_path, notice: "Price for #{@grade_price.grade_label} saved."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @grade_price.update(grade_price_params)
      redirect_to edit_admin_settings_path, notice: "#{@grade_price.grade_label} price updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @grade_price.destroy
    redirect_to edit_admin_settings_path, notice: "Grade price removed."
  end

  private

  def set_grade_price
    @grade_price = current_user.business.grade_prices.find(params[:id])
  end

  def grade_price_params
    params.require(:grade_price).permit(:grade, :price)
  end

  def ensure_admin!
    redirect_to root_path, alert: "Unauthorized" unless current_user.admin?
  end
end
