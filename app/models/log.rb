class Log < ApplicationRecord
  attr_accessor :send_whatsapp

  # Associations
  belongs_to :user, -> { with_deleted } # Employee association
  belongs_to :client, -> { with_deleted }, class_name: "User"

  has_one :invoice_log, dependent: :destroy
  has_one :invoice, through: :invoice_log

  # Validations
  validates :clock_in, presence: true
  validates :user, presence: true
  validate :cannot_clock_in_twice, on: :create

  before_create :generate_confirmation_token

  private

  def generate_confirmation_token
    self.confirmation_token ||= SecureRandom.hex(10) # Generates a secure token
  end

  def cannot_clock_in_twice
    return if user.blank?

    last_log = user.logs.order(:created_at).last
    if last_log && last_log.clock_out.nil?
      errors.add(:base, "You must clock out before clocking in again.")
    end
  end
end
