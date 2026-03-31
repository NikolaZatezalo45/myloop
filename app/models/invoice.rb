class Invoice < ApplicationRecord
  belongs_to :client, class_name: "User", optional: true
  belongs_to :business
  has_many :invoice_logs, dependent: :destroy
  has_many :logs, through: :invoice_logs

  enum status: { draft: 0, sent: 1, paid: 2 }

  validates :invoice_number, :invoice_date, presence: true
  validates :invoice_number, uniqueness: true

  before_validation :generate_invoice_number, on: :create, if: -> { invoice_number.blank? }

  def billed_to
    bill_to.presence || client&.full_name || "N/A"
  end

  def total
    invoice_logs.sum(:amount)
  end

  def self.next_number(business_id)
    last = where(business_id: business_id).order(:invoice_number).last
    seq  = last ? last.invoice_number.to_i + 1 : 1
    seq.to_s.rjust(6, "0")
  end

  private

  def generate_invoice_number
    self.invoice_number = Invoice.next_number(business_id)
  end
end
