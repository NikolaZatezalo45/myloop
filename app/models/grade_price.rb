class GradePrice < ApplicationRecord
  belongs_to :business

  validates :grade, presence: true,
                    inclusion: { in: 1..12 },
                    uniqueness: { scope: :business_id }
  validates :price, presence: true, numericality: { greater_than: 0 }

  def grade_label
    "Grade #{grade}"
  end
end
