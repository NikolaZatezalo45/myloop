class User < ApplicationRecord
  acts_as_paranoid

  GRADES = (1..12).to_a.freeze

  SUBJECTS = [
    "English",
    "Afrikaans",
    "Mathematics",
    "Mathematics Literacy",
    "Physical Sciences",
    "Life Sciences",
    "Accounting",
    "Business Studies",
    "Economics",
    "Geography",
    "History",
    "Life Orientation",
    "Computer Applications Technology",
    "Information Technology"
  ].freeze

  enum role: { admin: 0, employee: 1, client: 2 }

  # Associations
  belongs_to :business, optional: true
  has_many :logs
  has_many :employees_clients, foreign_key: :employee_id
  has_many :clients, through: :employees_clients, source: :client
  has_many :client_employees, foreign_key: :client_id, class_name: "EmployeesClient"
  has_many :employees, through: :client_employees, source: :employee

  devise :database_authenticatable, :recoverable, :registerable, :rememberable

  # Callbacks
  before_save :normalize_cell_number

  # Validations
  validates :grade, inclusion: { in: GRADES }, allow_nil: true
  validates :full_name, presence: true
  validates :full_name, uniqueness: { scope: :business_id }, if: -> { business.present? }
  validates :cell_number, presence: true
  validates :cell_number, uniqueness: { conditions: -> { with_deleted } }
  validates :password, length: { minimum: 4, maximum: 6 }, allow_nil: true
  validates :password, format: { with: /\A\d+\z/, message: "must contain only numbers" }, if: :validate_password?
  # Custom Validations
  # validate :business_or_parent_exclusive

  def send_reset_password_instructions
    token = set_reset_password_token

    begin
      WhatsappMessageService.new(
        to: cell_number,
        content_sid: "HXd90623f3bace77539faf17be53138ed8",
        variables: {
          "1" => self.full_name,
          "2" => token
        }
      ).send_template_message
    rescue Twilio::REST::RestError => e
      errors.add(:base, "We couldn't send the password reset instructions to your WhatsApp. Please contact support.")
    end
  end

  private
    def business_or_parent_exclusive
      return if business_id.nil? || parent_id.nil?

      errors.add(:base, "A user cannot belong to both a business and a parent.")
    end

    def normalize_cell_number
      self.cell_number = cell_number.gsub(/\s+/, "") if cell_number.present?
    end

    def reset_password_url(token)
      "#{Rails.application.credentials.dig(:frontend, :url)}/reset-password?token=#{token}"
    end

    def validate_password?
      new_record? || password.present?
    end
end
