class DashboardController < ApplicationController
  before_action :require_login

  def index
    case current_user.role
    when "admin"
      redirect_to admin_root_path
    when "staff"
      redirect_to staff_root_path
    when "claimant"
      redirect_to claimant_root_path
    end
  end
end
