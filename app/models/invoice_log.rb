class InvoiceLog < ApplicationRecord
  belongs_to :invoice
  belongs_to :log

  validates :amount, presence: true, numericality: { greater_than: 0 }
end
