class Users::RegistrationsController < Devise::RegistrationsController
  before_action :configure_permitted_parameters, if: :devise_controller?

  private

  def after_sign_up_path_for(resource)
    new_business_path # Change this to the correct route helper for your 'new business' page
  end

  def sign_up_params
    params.require(:user).permit(:full_name, :cell_number, :password, :password_confirmation)
  end

  # Permit additional fields for sign-up and account updates
  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :full_name, :cell_number, :password, :password_confirmation, :role ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :full_name, :cell_number, :password, :password_confirmation, :current_password ])
  end
end
