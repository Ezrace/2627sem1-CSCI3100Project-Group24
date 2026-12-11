class User < ApplicationRecord
  ROLES = %w[claimant staff admin].freeze

  belongs_to :facility, optional: true

  has_many :claims, dependent: :restrict_with_error
  has_many :audit_logs, dependent: :restrict_with_error

  has_secure_password

  attribute :role, :string, default: "claimant"

  scope :staff, -> { where(role: "staff") }
  scope :admins, -> { where(role: "admin") }
  scope :claimants, -> { where(role: "claimant") }

  before_validation :normalize_email

  validates :name, presence: true

  validates :email,
            presence: true,
            uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  validates :role, inclusion: { in: ROLES }

  validates :password,
            length: { minimum: 8 },
            allow_nil: true

  validates :facility, presence: true, if: :staff?

  def claimant?
    role == "claimant"
  end

  def staff?
    role == "staff"
  end

  def admin?
    role == "admin"
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
