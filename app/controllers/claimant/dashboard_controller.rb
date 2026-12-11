class Claimant::DashboardController < ApplicationController
  before_action :require_login

  def index
    @my_claims = current_user.claims
                             .includes(:item)
                             .order(created_at: :desc)
    @available_items = Item.where(status: "available")
                           .includes(:facility)
                           .order(found_at: :desc)
                           .limit(5)
  end
end
