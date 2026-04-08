require "twilio-ruby"

class InvoiceWhatsappService
  CONTENT_SID = "HXb654dbe70d0332c83b1c77d2f722a919".freeze

  def initialize(invoice, to_number)
    @invoice     = invoice
    @to          = format_number(to_number)
    @account_sid = Rails.application.credentials.dig(:twilio, :account_sid)
    @auth_token  = Rails.application.credentials.dig(:twilio, :auth_token)
    @from        = Rails.application.credentials.dig(:twilio, :whatsapp_number)
    @client      = Twilio::REST::Client.new(@account_sid, @auth_token)
  end

  def send_invoice
    @client.messages.create(
      from:              "whatsapp:#{@from}",
      to:                "whatsapp:#{@to}",
      content_sid:       CONTENT_SID,
      content_variables: content_variables.to_json
    )
  end

  private

  def content_variables
    {
      "1" => @invoice.billed_to,
      "2" => @invoice.invoice_number,
      "3" => format("%.2f", @invoice.total),
      "4" => @invoice.id
    }
  end

  def format_number(number)
    number.strip.sub(/^0/, "+27")
  end
end
