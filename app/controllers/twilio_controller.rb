class TwilioController < ApplicationController
  skip_before_action :verify_authenticity_token # Twilio won't send CSRF tokens

  def webhook
    # Get the incoming ID from the button click
    button_id = params[:ButtonPayload]

    if button_id.start_with?("confirm_")
      token = button_id.split("_").last
      confirm_log(token)
    elsif button_id.start_with?("deny_")
      token = button_id.split("_").last
      deny_log(token)
    else
      render plain: "Invalid response", status: :bad_request
    end
  end

  private

  def confirm_log(token)
    log = Log.find_by(confirmation_token: token)

    if log
      log.update(confirmed_by_supervisor: true, confirmation_token: nil)
      render plain: "Session confirmed successfully."
    else
      render plain: "Invalid or expired confirmation token.", status: :not_found
    end
  end

  def deny_log(token)
    log = Log.find_by(confirmation_token: token)

    if log
      log.update(confirmed_by_supervisor: false, confirmation_token: nil)
      render plain: "Session denied successfully."
    else
      render plain: "Invalid or expired confirmation token.", status: :not_found
    end
  end
end
