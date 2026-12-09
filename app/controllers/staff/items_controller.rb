class Staff::ItemsController < ApplicationController
  before_action :require_staff_or_admin
  before_action :set_item, only: [ :show, :edit, :update, :destroy ]
  before_action :authorize_facility!, only: [ :show, :edit, :update, :destroy ]

  def index
    @facility = current_facility

    @items = Item.includes(:facility).order(found_at: :desc)

    unless current_user.admin?
      @items = @items.where(facility: @facility)
    end

    if params[:status].present?
      @items = @items.where(status: params[:status])
    end

    if params[:keyword].present?
      sanitized = Item.sanitize_sql_like(params[:keyword].strip.downcase)
      pattern = "%#{sanitized}%"
      @items = @items.where(
        "LOWER(items.title) LIKE :pattern OR " \
        "LOWER(items.description) LIKE :pattern",
        pattern: pattern
      )
    end
  end

  def show
    @facility = @item.facility
  end

  def new
    @item = Item.new
    @facility = current_facility

    if current_user.admin?
      @facilities = Facility.order(:name)
    else
      @facilities = [ current_facility ].compact
    end
  end

  def create
    if current_user.admin?
      @facility = Facility.find_by(id: params[:item][:facility_id])
      unless @facility
        @item = Item.new(item_params)
        @facilities = Facility.order(:name)
        @item.errors.add(:facility_id, "must be selected")
        render :new, status: :unprocessable_entity
        return
      end
    else
      @facility = current_facility
    end

    @item = Item.new(item_params.merge(facility: @facility, status: "available"))

    if @item.save
      AuditLog.create!(
        user: current_user,
        item: @item,
        action: "item_created",
        details: "Item created by #{current_user.name} at #{@facility.name}"
      )
      redirect_to staff_items_path,
                  notice: "Item \"#{@item.title}\" was added successfully."
    else
      @facilities = Facility.order(:name) if current_user.admin?
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @facility = @item.facility
  end

  def update
    if @item.update(item_params)
      AuditLog.create!(
        user: current_user,
        item: @item,
        action: "item_updated",
        details: "Item updated by #{current_user.name}"
      )
      redirect_to staff_items_path,
                  notice: "Item \"#{@item.title}\" was updated successfully."
    else
      @facility = @item.facility
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    title = @item.title
    @item.destroy!

    AuditLog.create!(
      user: current_user,
      item_id: @item.id,
      action: "item_destroyed",
      details: "Item \"#{title}\" deleted by #{current_user.name}"
    )

    redirect_to staff_items_path,
                notice: "Item \"#{title}\" was removed."
  end

  private

  def set_item
    @item = Item.find(params[:id])
  end

  def item_params
    params.require(:item).permit(:title, :description, :category, :found_at, :found_location, :distinguishing_features, :facility_id)
  end
end
