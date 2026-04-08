class CreateInvoices < ActiveRecord::Migration[7.2]
  def change
    create_table :invoices, id: :uuid do |t|
      t.string :invoice_number, null: false
      t.date :invoice_date, null: false
      t.integer :status, null: false, default: 0
      t.references :client, type: :uuid, null: false, foreign_key: { to_table: :users }
      t.references :business, type: :uuid, null: false, foreign_key: true

      t.timestamps
    end

    add_index :invoices, :invoice_number, unique: true
  end
end
