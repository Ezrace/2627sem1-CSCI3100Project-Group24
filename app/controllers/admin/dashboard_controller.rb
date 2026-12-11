class Admin::DashboardController < Admin::BaseController
  def index
    @stats = {
      total_items: Item.count,
      total_claims: Claim.count,
      pending_claims: Claim.pending.count,
      collected_items: Item.collected.count,
      total_staff: User.staff.count,
      total_facilities: Facility.count
    }
  end
end
