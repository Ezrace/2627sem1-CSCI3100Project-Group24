class AuditLog < ApplicationRecord
  ACTIONS = %w[
    item_created
    claim_submitted
    claim_approved
    claim_rejected
    item_collected
  ].freeze

  belongs_to :user
  belongs_to :item

  validates :action, presence: true
  validates :action, inclusion: { in: ACTIONS }
end
