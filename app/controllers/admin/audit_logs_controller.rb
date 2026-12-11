class Admin::AuditLogsController < Admin::BaseController
  def index
    page = (params[:page] || 1).to_i
    per_page = 50
    offset = (page - 1) * per_page

    @logs = AuditLog.all
                    .includes(:user, :item)
                    .order(created_at: :desc)
                    .offset(offset)
                    .limit(per_page)

    @total_count = AuditLog.count
    @total_pages = (@total_count.to_f / per_page).ceil
    @current_page = page
  end
end
