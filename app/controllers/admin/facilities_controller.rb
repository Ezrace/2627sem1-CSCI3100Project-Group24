class Admin::FacilitiesController < Admin::BaseController
  before_action :set_facility, only: [ :edit, :update, :destroy ]

  def index
    @facilities = Facility.order(:name)
  end

  def new
    @facility = Facility.new
  end

  def create
    @facility = Facility.new(facility_params)
    if @facility.save
      redirect_to admin_facilities_path, notice: "Facility created."
    else
      render :new, status: 422
    end
  end

  def edit
  end

  def update
    if @facility.update(facility_params)
      redirect_to admin_facilities_path, notice: "Facility updated."
    else
      render :edit, status: 422
    end
  end

  def destroy
    if @facility.destroy
      redirect_to admin_facilities_path, notice: "Facility removed.", status: :see_other
    else
      redirect_to admin_facilities_path, alert: @facility.errors.full_messages.to_sentence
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
