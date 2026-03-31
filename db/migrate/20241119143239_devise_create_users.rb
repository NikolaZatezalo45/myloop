# frozen_string_literal: true

class DeviseCreateUsers < ActiveRecord::Migration[7.2]
  def change
    create_table :users, id: :uuid do |t|
      ## Database authenticatable
      t.string :encrypted_password, null: false, default: ""

      ## Authentication fields
      t.string :cell_number, null: false
      t.string :supervisor_cell_number
      t.integer :role, null: false, default: 0
      ## User details
      t.string :full_name, null: false # Full name of the user
      ## Associations
      t.references :business, type: :uuid, foreign_key: true, null: true

      ## Recoverable
      t.string   :reset_password_token
      t.datetime :reset_password_sent_at

      ## Rememberable
      t.datetime :remember_created_at

      ## Optional fields
      # Uncomment these if additional features are needed:
      # Trackable
      # t.integer  :sign_in_count, default: 0, null: false
      # t.datetime :current_sign_in_at
      # t.datetime :last_sign_in_at
      # t.string   :current_sign_in_ip
      # t.string   :last_sign_in_ip

      # Confirmable
      # t.string   :confirmation_token
      # t.datetime :confirmed_at
      # t.datetime :confirmation_sent_at
      # t.string   :unconfirmed_email # Only if using reconfirmable

      # Lockable
      # t.integer  :failed_attempts, default: 0, null: false # Only if lock strategy is :failed_attempts
      # t.string   :unlock_token # Only if using unlock strategy :email or :both
      # t.datetime :locked_at

      t.timestamps null: false
    end

    ## Indexes
    add_index :users, :cell_number, unique: true # Cell number is the primary authentication key
    add_index :users, :reset_password_token, unique: true

    # Uncomment for Confirmable
    # add_index :users, :confirmation_token, unique: true

    # Uncomment for Lockable
    # add_index :users, :unlock_token, unique: true
  end
end
