class UsersController < ApplicationController
  def new
    @user = User.new(role: "claimant")
    @facilities = Facility.order(:name)

    if params[:role] == "staff" || params[:role] == "admin"
      require_admin
      return if performed?
      @user.role = params[:role]
    end
  end

  def create
    @user = User.new(user_params)
    @user.role = "claimant"
    @user.facility_id = nil

    if @user.staff? || @user.admin?
      require_admin
      return if performed?
    end

    if @user.save
      redirect_to login_path,
                  notice: "Account created successfully. Please log in."
    else
      @facilities = Facility.order(:name)
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
