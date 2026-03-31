class CreateEmployeesClients < ActiveRecord::Migration[7.2]
  def change
    create_table :employees_clients, id: :uuid do |t|
      t.uuid :employee_id, null: false
      t.uuid :client_id, null: false

      t.timestamps
    end

    # Add unique index to prevent duplicate assignments
    add_index :employees_clients, [ :employee_id, :client_id ], unique: true

    # Add foreign key constraints
    add_foreign_key :employees_clients, :users, column: :employee_id
    add_foreign_key :employees_clients, :users, column: :client_id
  end
end
