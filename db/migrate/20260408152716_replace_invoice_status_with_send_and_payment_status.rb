class ReplaceInvoiceStatusWithSendAndPaymentStatus < ActiveRecord::Migration[7.2]
  def up
    add_column :invoices, :send_status, :integer, default: 0, null: false
    add_column :invoices, :payment_status, :integer, default: 0, null: false
    add_column :invoices, :amount_outstanding, :decimal, precision: 10, scale: 2

    # Migrate existing data
    # draft(0) → send_status: ready(0), payment_status: unpaid(0)
    # sent(1)  → send_status: sent_via_whatsapp(2), payment_status: unpaid(0)
    # paid(2)  → send_status: sent_via_whatsapp(2), payment_status: paid(2)
    execute <<~SQL
      UPDATE invoices SET send_status = CASE
        WHEN status = 0 THEN 0
        WHEN status = 1 THEN 2
        WHEN status = 2 THEN 2
      END,
      payment_status = CASE
        WHEN status = 2 THEN 2
        ELSE 0
      END
    SQL

    remove_column :invoices, :status
  end

  def down
    add_column :invoices, :status, :integer, default: 0, null: false

    execute <<~SQL
      UPDATE invoices SET status = CASE
        WHEN payment_status = 2 THEN 2
        WHEN send_status IN (1, 2, 3) THEN 1
        ELSE 0
      END
    SQL

    remove_column :invoices, :send_status
    remove_column :invoices, :payment_status
    remove_column :invoices, :amount_outstanding
  end
end
