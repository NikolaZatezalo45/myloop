class CreateInvoiceLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :invoice_logs, id: :uuid do |t|
      t.references :invoice, type: :uuid, null: false, foreign_key: true
      t.references :log, type: :uuid, null: false, foreign_key: true
      t.decimal :amount, null: false, precision: 10, scale: 2

      t.timestamps
    end

    add_index :invoice_logs, [:invoice_id, :log_id], unique: true
  end
end
