# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  # def new
  #   super
  # end

  # POST /resource/sign_in
  def create
    params[:user][:remember_me] = true
    super
  end

  # DELETE /resource/sign_out
  # def destroy
  #   super
  # end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
  #
  #
  def after_sign_in_path_for(resource)
    if resource.admin?
      # Redirect to the dashboard for the admin's business
      if resource.business_id.present?
        admin_business_dashboard_path(resource.business)
      else
        new_business_path # Redirect to create a business if no business exists
      end
    elsif resource.employee?
      employee_dashboard_path # Redirect employees to their dashboard
    elsif resource.client?
      client_dashboard_path # Redirect clients to their dashboard
    else
      root_path # Default fallback
    end
  end
end
