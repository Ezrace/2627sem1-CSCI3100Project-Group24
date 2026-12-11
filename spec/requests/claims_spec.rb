require "rails_helper"

RSpec.describe "Claims", type: :request do
  let!(:facility) do
    Facility.find_or_create_by!(name: "Test Library") do |f|
      f.location = "Test Campus"
    end
  end

  let!(:claimant) do
    User.create!(
      name: "Test Claimant",
      email: "claimant@test.example.com",
      password: "Password123!",
      role: "claimant"
    )
  end

  let!(:staff) do
    User.create!(
      name: "Test Staff",
      email: "staff@test.example.com",
      password: "Password123!",
      role: "staff",
      facility: facility
    )
  end

  let!(:item) do
    Item.create!(
      title: "Test Earbuds",
      description: "Found in the library",
      category: "Electronics",
      found_at: Time.current,
      facility_id: facility.id
    )
  end

  let(:valid_params) do
    {
      claim: {
        contact_details: "test@example.com",
        evidence: "A small scratch on the case"
      }
    }
  end

  def login_as(user)
    post login_path, params: {
      email: user.email,
      password: "Password123!"
    }
  end

  describe "GET /items/:item_id/claims/new" do
    it "displays the claim form for a claimant" do
      login_as(claimant)

      get new_item_claim_path(item)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Ownership Evidence")
    end

    it "requires login" do
      get new_item_claim_path(item)

      expect(response).to redirect_to(login_path)
    end

    it "denies staff access to the claim form" do
      login_as(staff)

      get new_item_claim_path(item)

      expect(response).to redirect_to(root_path)
    end

    it "rejects claims for unavailable items" do
      login_as(claimant)

      item.update!(status: "collected")

      get new_item_claim_path(item)

      expect(response).to redirect_to(item_path(item))
    end
  end

  describe "POST /items/:item_id/claims" do
    it "creates a claim and updates the item status" do
      login_as(claimant)

      expect {
        post item_claims_path(item),
             params: valid_params
      }.to change(Claim, :count).by(1)

      claim = claimant.claims.last

      expect(claim.status).to eq("pending")
      expect(claim.item).to eq(item)
      expect(item.reload.status).to eq("claim_pending")
      expect(response).to redirect_to(claims_path)
    end

    it "creates an audit log" do
      login_as(claimant)

      expect {
        post item_claims_path(item),
             params: valid_params
      }.to change(AuditLog, :count).by(1)

      log = AuditLog.last

      expect(log.action).to eq("claim_submitted")
      expect(log.user).to eq(claimant)
      expect(log.item).to eq(item)
    end

    it "rejects empty ownership evidence" do
      login_as(claimant)

      expect {
        post item_claims_path(item), params: {
          claim: {
            contact_details: "test@example.com",
            evidence: ""
          }
        }
      }.not_to change(Claim, :count)

      expect(response).to have_http_status(422)
      expect(item.reload.status).to eq("available")
      expect(AuditLog.count).to eq(0)
    end

    it "prevents duplicate claims" do
      login_as(claimant)

      post item_claims_path(item),
           params: valid_params

      expect {
        post item_claims_path(item),
             params: valid_params
      }.not_to change(Claim, :count)

      expect(response).to have_http_status(422)
    end

    it "rejects unauthenticated submissions" do
      expect {
        post item_claims_path(item),
             params: valid_params
      }.not_to change(Claim, :count)

      expect(response).to redirect_to(login_path)
    end

    it "prevents staff from submitting claims" do
      login_as(staff)

      expect {
        post item_claims_path(item),
             params: valid_params
      }.not_to change(Claim, :count)

      expect(response).to redirect_to(root_path)
    end

    it "ignores attempts to set another user or status" do
      login_as(claimant)

      post item_claims_path(item), params: {
        claim: {
          contact_details: "test@example.com",
          evidence: "Synthetic evidence",
          user_id: staff.id,
          status: "approved"
        }
      }

      claim = claimant.claims.last

      expect(claim.user_id).to eq(claimant.id)
      expect(claim.status).to eq("pending")
    end
  end

  describe "GET /claims" do
    it "displays the current user's claims" do
      login_as(claimant)

      post item_claims_path(item),
           params: valid_params

      get claims_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Test Earbuds")
    end

    it "does not display another user's claims" do
      other_user = User.create!(
        name: "Other Claimant",
        email: "other@test.example.com",
        password: "Password123!",
        role: "claimant"
      )

      other_item = Item.create!(
        title: "Private Test Umbrella",
        description: "Found near the entrance",
        category: "Accessories",
        found_at: Time.current,
        facility: facility
      )

      ClaimSubmission.call(
        Claim.new(
          item: other_item,
          user: other_user,
          contact_details: "other@test.example.com",
          evidence: "Private evidence"
        )
      )

      login_as(claimant)

      get claims_path

      expect(response).to have_http_status(:ok)

      expect(response.body)
        .not_to include("Private Test Umbrella")

      expect(response.body)
        .not_to include("Private evidence")
    end
  end

  describe "GET /claims/:id" do
    it "allows users to view their own claim" do
      login_as(claimant)

      post item_claims_path(item),
           params: valid_params

      claim = claimant.claims.last

      get claim_path(claim)

      expect(response).to have_http_status(:ok)

      expect(response.body)
        .to include("A small scratch on the case")
    end

    it "prevents direct access to another user's claim" do
      other_user = User.create!(
        name: "Other Claimant",
        email: "other@test.example.com",
        password: "Password123!",
        role: "claimant"
      )

      other_claim = ClaimSubmission.call(
        Claim.new(
          item: item,
          user: other_user,
          contact_details: "other@test.example.com",
          evidence: "Private ownership evidence"
        )
      )

      login_as(claimant)

      get claim_path(other_claim)

      expect(response).to have_http_status(:not_found)

      expect(response.body)
        .not_to include("Private ownership evidence")
    end
  end
end
