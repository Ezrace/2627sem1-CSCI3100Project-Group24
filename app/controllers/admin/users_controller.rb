class Admin::UsersController < Admin::BaseController
  before_action :set_user, only: [ :edit, :update ]

  def index
    @users = User.includes(:facility).order(:name, :id)
  end

  def new
    @user = User.new(role: "staff")
  end

  def create
    @user = User.new(account_params)
    if @user.save
      redirect_to admin_users_path, notice: "Account created."
    else
      render :new, status: 422
    end
  end

  def edit
  end

  def update
    attributes = account_params
    if @user == current_user && attributes.key?(:role) && attributes[:role] != "admin"
      @user.errors.add(:role, "must remain admin for your own account")
      return render :edit, status: 422
    end
    if @user.update(attributes)
      redirect_to admin_users_path, notice: "Account updated."
    else
      render :edit, status: 422
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def account_params
    fields = [ :name, :email, :role, :facility_id ]
    fields << :password if action_name == "create"
    attributes = params.require(:user).permit(*fields)
    if attributes.key?(:role) && attributes[:role] != "staff"
      attributes[:facility_id] = nil
    end
    attributes
  end
end
