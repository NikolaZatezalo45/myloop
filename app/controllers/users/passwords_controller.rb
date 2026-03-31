class Users::PasswordsController < Devise::PasswordsController
  def edit
    if params[:token].present?
      params[:reset_password_token] = params[:token]
    end
    super
  end

  def create
    @user = User.find_by(cell_number: params[:user][:cell_number])

    if @user.present?
      @user.send_reset_password_instructions
      redirect_to new_session_path(:user), notice: "PIN reset instructions sent to your WhatsApp."
    else
      # Add an error to the @user instance if no matching user is found
      @user = User.new(cell_number: params[:user][:cell_number]) # Retain the entered number in the form
      @user.errors.add(:cell_number, "not found")
      render :new
    end
  end

  protected

  def recoverable_scope
    User.find_by(cell_number: params[:user][:cell_number])
  end
end
