class Business < ApplicationRecord
  # Associations
  has_many :users, dependent: :destroy

  # Validations
  validates :name, presence: true
end
