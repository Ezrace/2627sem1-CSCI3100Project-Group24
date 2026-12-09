class ItemsController < ApplicationController
  def index
    @facilities = Facility.order(:name)

    @categories = Item.distinct
                      .order(:category)
                      .pluck(:category)

    @items = Item.search(
      keyword: params[:keyword],
      category: params[:category],
      facility_id: params[:facility_id]
    ).includes(:facility)
  end

  def show
    @item = Item.find(params[:id])
  end
end
