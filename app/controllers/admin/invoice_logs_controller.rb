class Admin::InvoiceLogsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_admin!

  def destroy
    invoice_log = InvoiceLog.find(params[:id])
    invoice     = invoice_log.invoice
    invoice_log.destroy
    redirect_to edit_admin_invoice_path(invoice), notice: "Session removed from invoice."
  end

  private

  def ensure_admin!
    redirect_to root_path, alert: "Unauthorized" unless current_user.admin?
  end
end
