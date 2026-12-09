class Staff::CollectionsController < ApplicationController
  before_action :require_staff_or_admin
  before_action :set_claim, only: [ :create ]
  before_action :authorize_facility!, only: [ :create ]

  def create
    @facility = @claim.item.facility

    ActiveRecord::Base.transaction do
      claim = Claim.lock.find(@claim.id)
      item = claim.item.lock!

      unless claim.approved?
        redirect_to staff_claim_path(claim),
                    alert: "Claim must be approved before collection."
        return
      end

      if CollectionRecord.exists?(claim_id: claim.id)
        redirect_to staff_claim_path(claim),
                    alert: "Item has already been collected."
        return
      end

      CollectionRecord.create!(
        claim: claim,
        staff: current_user,
        collected_at: Time.current
      )

      item.update!(status: "collected")

      AuditLog.create!(
        user: current_user,
        item: item,
        action: "item_collected",
        details: "Item collected by #{current_user.name} at #{Time.current.strftime("%d %B %Y, %H:%M")}"
      )

      redirect_to staff_claims_path,
                  notice: "Item \"#{item.title}\" has been collected."
    end
  end

  private

  def set_claim
    @claim = Claim.find(params[:claim_id])
  end
end
