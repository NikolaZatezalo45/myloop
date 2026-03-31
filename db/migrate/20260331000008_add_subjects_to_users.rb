class AddSubjectsToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :subjects, :string, array: true, default: []
    add_index  :users, :subjects, using: :gin
  end
end
