class UpdateInvoicesForMultiStudent < ActiveRecord::Migration[7.2]
  def change
    add_column :invoices, :bill_to, :string
    change_column_null :invoices, :client_id, true
  end
end
