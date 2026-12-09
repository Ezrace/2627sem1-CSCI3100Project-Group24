class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  helper_method :current_user, :logged_in?

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def require_login
    return if logged_in?

    redirect_to login_path, alert: "Please log in first."
    nil
  end

  def require_staff
    require_login
    return if performed?

    unless current_user.staff?
      redirect_to root_path, alert: "Access denied."
      nil
    end
  end

  def require_admin
    require_login
    return if performed?

    unless current_user.admin?
      redirect_to root_path, alert: "Access denied."
      nil
    end
  end

  def require_staff_or_admin
    require_login
    return if performed?

    unless current_user.staff? || current_user.admin?
      redirect_to root_path, alert: "Access denied."
      nil
    end
  end

  def current_facility
    @current_facility ||= current_user&.facility
  end

  def authorize_facility!
    return if current_user.admin?

    record = @item || @claim

    if record.respond_to?(:facility_id) && record.facility_id != current_facility&.id
      redirect_to root_path, alert: "You can only manage records from your own facility."
      nil
    elsif record.respond_to?(:item) && record.item&.facility_id != current_facility&.id
      redirect_to root_path, alert: "You can only manage records from your own facility."
      nil
    end
  end
end
