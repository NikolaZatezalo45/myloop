class Business < ApplicationRecord
  has_one_attached :logo

  # Associations
  has_many :users, dependent: :destroy

  # Validations
  validates :name, presence: true
end
