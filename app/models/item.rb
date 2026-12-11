class Item < ApplicationRecord
  STATUSES = %w[
    available
    claim_pending
    collected
  ].freeze

  belongs_to :facility

  has_many :claims, dependent: :restrict_with_error
  has_many :audit_logs, dependent: :restrict_with_error

  attribute :status, :string, default: "available"

  scope :collected, -> { where(status: "collected") }
  scope :available_items, -> { where(status: "available") }
  scope :claim_pending_items, -> { where(status: "claim_pending") }

  validates :title, presence: true
  validates :description, presence: true
  validates :category, presence: true
  validates :found_at, presence: true

  validates :status, inclusion: { in: STATUSES }

  def available?
    status == "available"
  end

  def claim_pending?
    status == "claim_pending"
  end

  def collected?
    status == "collected"
  end

  def self.search(keyword: nil, category: nil, facility_id: nil)
    results = all

    if keyword.present?
      sanitized = sanitize_sql_like(keyword.strip.downcase)
      pattern = "%#{sanitized}%"

      results = results.where(
        "LOWER(items.title) LIKE :pattern OR " \
        "LOWER(items.description) LIKE :pattern",
        pattern: pattern
      )
    end

    if category.present?
      results = results.where(category: category)
    end

    if facility_id.present?
      results = results.where(facility_id: facility_id)
    end

    results.order(found_at: :desc)
  end
end
