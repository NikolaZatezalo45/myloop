class AddBankingDetailsToBusinesses < ActiveRecord::Migration[7.2]
  def change
    add_column :businesses, :owner_name,      :string
    add_column :businesses, :phone,           :string
    add_column :businesses, :email,           :string
    add_column :businesses, :banking_details, :text
  end
end
