# frozen_string_literal: true

class CreateBusinesses < ActiveRecord::Migration[7.2]
  def change
    enable_extension 'pgcrypto'

    create_table :businesses, id: :uuid do |t|
      t.string :name, null: false # Ensure business names are unique

      t.timestamps
    end
  end
end
