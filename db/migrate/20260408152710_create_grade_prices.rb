class CreateGradePrices < ActiveRecord::Migration[7.2]
  def change
    create_table :grade_prices, id: :uuid, default: -> { "gen_random_uuid()" } do |t|
      t.integer :grade, null: false
      t.decimal :price, precision: 10, scale: 2, null: false
      t.uuid :business_id, null: false

      t.timestamps
    end

    add_index :grade_prices, [ :business_id, :grade ], unique: true
    add_foreign_key :grade_prices, :businesses
  end
end
