class InvoicePdfsController < ApplicationController
  def show
    invoice = Invoice.includes(:client, :business, invoice_logs: { log: [:user, :client] })
                     .find(params[:id])
    pdf = InvoicePdfService.new(invoice).render
    send_data pdf,
              filename:    "#{invoice.invoice_number}.pdf",
              type:        "application/pdf",
              disposition: "inline"
  end
end
