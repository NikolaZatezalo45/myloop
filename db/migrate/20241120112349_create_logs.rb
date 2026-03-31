class CreateLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :logs, id: :uuid do |t|
      t.references :user, type: :uuid, null: false, foreign_key: true
      t.references :client, type: :uuid, foreign_key: { to_table: :users }, null: true
      t.string :confirmation_token
      t.datetime :clock_in
      t.datetime :clock_out
      t.boolean :confirmed_by_supervisor, default: nil # Pending by default

      t.timestamps
    end
  end
end
