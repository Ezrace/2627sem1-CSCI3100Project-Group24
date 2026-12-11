class ClaimSubmission
  def self.call(claim)
    item = claim.item

    item.with_lock(requires_new: true) do
      claim.save!

      item.update!(
        status: "claim_pending"
      )

      AuditLog.create!(
        user: claim.user,
        item: item,
        action: "claim_submitted",
        details: "Ownership claim submitted."
      )
    end

    claim
  end
end
