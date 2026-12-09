class CollectionRecord < ApplicationRecord
  belongs_to :claim
  belongs_to :staff, class_name: "User"

  validates :collected_at, presence: true
  validates :claim_id, uniqueness: true

  validate :claim_must_be_approved
  validate :authorized_staff

  private

  def claim_must_be_approved
    return if claim.nil? || claim.approved?

    errors.add(:claim, "must be approved before collection")
  end

  def authorized_staff
    return if staff.nil? || claim.nil? || claim.item.nil?

    unless staff.staff? &&
           staff.facility_id == claim.item.facility_id
      errors.add(
        :staff,
        "must belong to the item's facility"
      )
    end
  end
end
