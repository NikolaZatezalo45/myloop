class Invoice < ApplicationRecord
  belongs_to :client, class_name: "User", optional: true
  belongs_to :business
  has_many :invoice_logs, dependent: :destroy
  has_many :logs, through: :invoice_logs

  enum :send_status, { ready: 0, sent_via_email: 1, sent_via_whatsapp: 2, sent: 3 }
  enum :payment_status, { unpaid: 0, partially_paid: 1, paid: 2 }

  scope :search_query, ->(q) {
    left_joins(:client).where(
      "invoices.invoice_number ILIKE :q OR invoices.bill_to ILIKE :q OR users.full_name ILIKE :q",
      q: "%#{q.strip}%"
    )
  }
  scope :by_payment_status, ->(s) { where(payment_status: s) }
  scope :by_send_status,    ->(s) { where(send_status: s) }
  scope :from_date,         ->(d) { where("invoice_date >= ?", d) }
  scope :to_date,           ->(d) { where("invoice_date <= ?", d) }

  validates :invoice_number, :invoice_date, presence: true
  validates :invoice_number, uniqueness: true

  before_validation :generate_invoice_number, on: :create, if: -> { invoice_number.blank? }

  def billed_to
    bill_to.presence || client&.full_name || "N/A"
  end

  def total
    invoice_logs.sum(:amount)
  end

  def amount_due
    amount_outstanding.presence || total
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
