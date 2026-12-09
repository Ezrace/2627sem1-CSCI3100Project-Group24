class ClaimsController < ApplicationController
  before_action :require_claimant
  before_action :set_item, only: [:new, :create]
  before_action :prevent_caching

  def index
    @claims = current_user.claims
                          .includes(item: :facility)
                          .order(created_at: :desc)
  end

  def show
    @claim = current_user.claims.find_by(id: params[:id])

    return head :not_found unless @claim
  end

  def new
    unless @item.available?
      redirect_to item_path(@item),
                  alert: "This item is no longer available."

      return
    end

    @claim = current_user.claims.build(
      item: @item
    )
  end

  def create
    @claim = current_user.claims.build(
      claim_params
    )

    @claim.item = @item
    @claim.status = "pending"

    ClaimSubmission.call(@claim)

    redirect_to claims_path,
                notice: "Your claim was submitted successfully.",
                status: :see_other

  rescue ActiveRecord::RecordInvalid => error
    raise unless error.record.equal?(@claim)

    render :new, status: 422

  rescue ActiveRecord::RecordNotUnique,
         ActiveRecord::LockWaitTimeout

    redirect_to item_path(@item),
                alert: "The item may no longer be available. Please try again.",
                status: :see_other
  end

  private

  def set_item
    @item = Item.find(params[:item_id])
  end

  def require_claimant
    require_login

    return if performed?
    return if current_user.claimant?

    redirect_to root_path,
                alert: "Only claimants can access this page."
  end

  def claim_params
    params.require(:claim).permit(
      :contact_details,
      :evidence
    )
  end

  def prevent_caching
    response.headers["Cache-Control"] = "no-store"
  end
end