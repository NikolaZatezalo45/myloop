class ApplicationController < ActionController::Base
  before_action :configure_permitted_parameters, if: :devise_controller?
  include Pagy::Backend
  include Pundit::Authorization
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  allow_browser versions: :modern

  private

    def configure_permitted_parameters
      devise_parameter_sanitizer.permit(:sign_up, keys: [ :full_name, :cell_number, :role, :business_id ])
      devise_parameter_sanitizer.permit(:account_update, keys: [ :full_name, :cell_number, :role, :business_id ])
    end

    def user_not_authorized
      flash[:alert] = "You are not authorized to perform this action."
      redirect_to(request.referrer || root_path)
    end
end
