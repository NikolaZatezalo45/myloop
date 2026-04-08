class InvoiceMailer < ApplicationMailer
  def send_invoice(invoice, recipient_email)
    @invoice = invoice
    @business = invoice.business

    pdf = InvoicePdfService.new(@invoice).render
    attachments["#{@invoice.invoice_number}.pdf"] = {
      mime_type: "application/pdf",
      content:   pdf
    }

    mail(
      to:      recipient_email,
      subject: "Invoice #{@invoice.invoice_number} from #{@business.name}"
    )
  end
end
