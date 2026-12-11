class Staff::DashboardController < ApplicationController
  before_action :require_staff_or_admin

  def index
    @facility = current_facility

    if @facility
      @available_items = Item.where(facility: @facility, status: "available").count
      @pending_claims_count = Claim.joins(:item)
                                   .where(items: { facility_id: @facility.id })
                                   .where(status: "pending")
                                   .count
      @pending_claims = Claim.joins(:item)
                             .includes(:user, :item)
                             .where(items: { facility_id: @facility.id })
                             .where(status: "pending")
                             .order(created_at: :asc)
      @collected_this_month = Item.where(facility: @facility, status: "collected")
                                  .where("updated_at >= ?", 1.month.ago)
                                  .count

      @recent_activity = AuditLog.where(item_id: Item.where(facility: @facility).select(:id))
                                 .includes(:user, :item)
                                 .order(created_at: :desc)
                                 .limit(10)
    else
      @available_items = Item.where(status: "available").count
      @pending_claims_count = Claim.where(status: "pending").count
      @pending_claims = Claim.where(status: "pending")
                             .includes(:user, :item)
                             .order(created_at: :asc)
      @collected_this_month = Item.where(status: "collected")
                                  .where("updated_at >= ?", 1.month.ago)
                                  .count

      @recent_activity = AuditLog.includes(:user, :item)
                                 .order(created_at: :desc)
                                 .limit(10)
    end
  end
end
