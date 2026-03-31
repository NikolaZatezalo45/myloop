class Users::ConfirmationsController < Devise::ConfirmationsController
  # Override the method to find the user by cell_number
  protected

  def find_user
    self.resource = resource_class.find_by(cell_number: params[resource_name][:cell_number])
    unless resource
      set_flash_message!(:alert, :not_found_in_database)
      redirect_to new_user_confirmation_path
    end
  end
end
