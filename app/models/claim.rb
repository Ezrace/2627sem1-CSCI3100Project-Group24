class Claim < ApplicationRecord
  STATUSES = %w[pending approved rejected].freeze

  belongs_to :item
  belongs_to :user
  belongs_to :reviewer, class_name: "User", optional: true

  has_one :collection_record,
          dependent: :restrict_with_error

  attribute :status, :string, default: "pending"

  scope :pending, -> { where(status: "pending") }
  scope :approved, -> { where(status: "approved") }
  scope :rejected, -> { where(status: "rejected") }

  validates :contact_details, presence: true
  validates :evidence, presence: true

  validates :status, inclusion: { in: STATUSES }

  validate :claimant_role
  validate :item_must_be_available, on: :create
  validate :only_one_active_claim

  def pending?
    status == "pending"
  end

  def approved?
    status == "approved"
  end

  def rejected?
    status == "rejected"
  end

  private

  def claimant_role
    return if user.nil? || user.claimant?

    errors.add(:user, "must be a claimant")
  end

  def item_must_be_available
    return if item.nil? || item.available?

    errors.add(:item, "is not available for claiming")
  end

  def only_one_active_claim
    return unless item.present?
    return unless %w[pending approved].include?(status)

    existing_claims = item.claims
                          .where(status: %w[pending approved])
                          .where.not(id: id)

    if existing_claims.exists?
      errors.add(:item, "already has an active claim")
    end
  end
end
