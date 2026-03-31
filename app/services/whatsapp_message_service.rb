require "twilio-ruby"

class WhatsappMessageService
  def initialize(to:, content_sid:, variables:)
    @to                    = format_to_number(to)
    @content_sid           = content_sid
    @variables             = variables
    @account_sid           = fetch_credential(:account_sid)
    @auth_token            = fetch_credential(:auth_token)
    @whatsapp_number       = fetch_credential(:whatsapp_number)

    @client = Twilio::REST::Client.new(@account_sid, @auth_token)
  end

  def send_template_message
    unless Flipper.enabled?(:whatsapp_service)
      Rails.logger.info "send_template_message skipped because the whatsapp_service feature toggle is off"
      return
    end
    @client.api.v2010.messages.create(
      to:                    "whatsapp:#{@to}",
      from:                  "whatsapp:#{@whatsapp_number}",
      content_sid:           @content_sid,
      content_variables:     @variables.to_json
    )
  end

  private

    def fetch_credential(key)
      Rails.application.credentials.dig(:twilio, key)
    end

    def format_to_number(number)
      # Format South African numbers properly
      number.strip.sub(/^0/, "+27")
    end
end
