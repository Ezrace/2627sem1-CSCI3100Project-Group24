class Admin::FacilitiesController < Admin::BaseController
  before_action :set_facility, only: [ :edit, :update, :destroy ]

  def index
    @facilities = Facility.all.order(:name)
    @facility = Facility.new
  end

  def new
    @facility = Facility.new
  end

  def create
    @facility = Facility.new(facility_params)
    if @facility.save
      redirect_to admin_facilities_path, notice: "Facility created."
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @facility.update(facility_params)
      redirect_to admin_facilities_path, notice: "Facility updated."
    else
      render :edit
    end
  end

  def destroy
    if @facility.items.exists? || @facility.users.exists?
      redirect_to admin_facilities_path, alert: "Cannot delete: facility has associated items/users."
    else
      @facility.destroy
      redirect_to admin_facilities_path, notice: "Facility deleted."
    end
  end

  private

  def set_facility
    @facility = Facility.find(params[:id])
  end

  def facility_params
    params.require(:facility).permit(:name, :location)
  end
end
