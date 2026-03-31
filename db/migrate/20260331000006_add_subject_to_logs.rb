class AddSubjectToLogs < ActiveRecord::Migration[7.2]
  def change
    add_column :logs, :subject, :string
  end
end
