class Staff::ClaimsController < ApplicationController
  before_action :require_staff_or_admin
  before_action :set_claim, only: [ :show, :update ]
  before_action :authorize_facility!, only: [ :show, :update ]

  def index
    @facility = current_facility

    @claims = Claim.joins(:item)
                   .includes(:item, :user)
                   .order(created_at: :desc)

    unless current_user.admin?
      @claims = @claims.where(items: { facility_id: @facility.id })
    end

    if params[:status].present?
      @claims = @claims.where(status: params[:status])
    else
      @claims = @claims.where(status: "pending")
    end
  end

  def show
    @facility = @claim.item.facility
  end

  def update
    @facility = @claim.item.facility

    ActiveRecord::Base.transaction do
      # Reload with lock to prevent concurrent modifications
      @claim.reload
      item = @claim.item.lock!

      if params[:claim_action] == "approve"
        unless item.available?
          redirect_to staff_claims_path,
                      alert: "Item is no longer available for claiming."
          return
        end

        unless @claim.pending?
          redirect_to staff_claims_path,
                      alert: "Claim has already been reviewed."
          return
        end

        @claim.update!(status: "approved", reviewer: current_user, reviewed_at: Time.current)
        item.update!(status: "claim_pending")

        AuditLog.create!(
          user: current_user,
          item: item,
          action: "claim_approved",
          details: "Claim #{@claim.id} approved by #{current_user.name}"
        )

        redirect_to staff_claims_path,
                    notice: "Claim approved. Item status changed to 'Claim Pending'."
      elsif params[:claim_action] == "reject"
        unless @claim.pending?
          redirect_to staff_claims_path,
                      alert: "Claim has already been reviewed."
          return
        end

        @claim.update!(status: "rejected", reviewer: current_user, reviewed_at: Time.current)
        item.update!(status: "available")

        AuditLog.create!(
          user: current_user,
          item: item,
          action: "claim_rejected",
          details: "Claim #{@claim.id} rejected by #{current_user.name}"
        )

        redirect_to staff_claims_path,
                    notice: "Claim rejected. Item returned to 'Available'."
      else
        redirect_to staff_claim_path(@claim),
                    alert: "Invalid action."
      end
    end
  end

  private

  def set_claim
    @claim = Claim.find(params[:id])
  end
end
