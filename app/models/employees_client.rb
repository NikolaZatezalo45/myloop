class EmployeesClient < ApplicationRecord
  # Associations
  belongs_to :employee, class_name: "User"
  belongs_to :client, class_name: "User"

  # Optional: Add validations if needed
  validates :employee_id, presence: true
  validates :client_id, presence: true
end
