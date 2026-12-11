class Admin::AuditLogsController < Admin::BaseController
  def index
    @logs = AuditLog.includes(:item, :user).order(created_at: :desc, id: :desc)
  end
end
