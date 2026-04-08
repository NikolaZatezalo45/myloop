class Business < ApplicationRecord
  has_one_attached :logo

  # Associations
  has_many :users, dependent: :destroy
  has_many :grade_prices, dependent: :destroy

  # Validations
  validates :name, presence: true
end
