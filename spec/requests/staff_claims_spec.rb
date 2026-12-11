require "rails_helper"

RSpec.describe "Staff Claims", type: :request do
  let!(:library) do
    Facility.create!(name: "University Library", location: "Central Campus")
  end

  let!(:sports_centre) do
    Facility.create!(name: "Sports Centre", location: "Sports Complex")
  end

  let!(:staff_user) do
    User.create!(
      name: "Staff Member",
      email: "staff@example.com",
      password: "Password123!",
      role: "staff",
      facility: library
    )
  end

  let!(:admin_user) do
    User.create!(
      name: "Admin User",
      email: "admin@example.com",
      password: "Password123!",
      role: "admin"
    )
  end

  let!(:other_staff_user) do
    User.create!(
      name: "Other Staff",
      email: "otherstaff@example.com",
      password: "Password123!",
      role: "staff",
      facility: sports_centre
    )
  end

  let!(:claimant_user) do
    User.create!(
      name: "Claimant",
      email: "claimant@example.com",
      password: "Password123!",
      role: "claimant"
    )
  end

  let!(:item_at_library) do
    Item.create!(
      title: "Lost Book",
      description: "Found near circulation desk",
      category: "Books",
      found_at: Time.current,
      facility: library,
      status: "available"
    )
  end

  let!(:item_at_sports_centre) do
    Item.create!(
      title: "Lost Tennis Racket",
      description: "Found on court 3",
      category: "Sports Equipment",
      found_at: Time.current,
      facility: sports_centre,
      status: "available"
    )
  end

  let!(:pending_claim) do
    claim = Claim.create!(
      item: item_at_library,
      user: claimant_user,
      contact_details: "John Doe, john@example.com, +123456789",
      evidence: "I lost this book last Tuesday. It has my name written inside.",
      status: "pending"
    )
    item_at_library.update!(status: "claim_pending")
    claim
  end

  let!(:pending_claim_sports) do
    claim = Claim.create!(
      item: item_at_sports_centre,
      user: claimant_user,
      contact_details: "Jane Smith, jane@example.com, +987654321",
      evidence: "I left my racket on court 3.",
      status: "pending"
    )
    item_at_sports_centre.update!(status: "claim_pending")
    claim
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: "Password123!" }
    follow_redirect! if response.redirect?
  end

  describe "GET /staff/claims" do
    it "allows staff to view pending claims for their facility" do
      sign_in(staff_user)
      get staff_claims_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost Book")
      expect(response.body).not_to include("Lost Tennis Racket")
    end

    it "allows admin to view all claims" do
      sign_in(admin_user)
      get staff_claims_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost Book")
      expect(response.body).to include("Lost Tennis Racket")
    end

    it "prevents staff from viewing another facility's claims" do
      sign_in(staff_user)
      get staff_claims_path

      expect(response.body).not_to include("Lost Tennis Racket")
    end

    it "redirects unauthenticated users" do
      get staff_claims_path

      expect(response).to redirect_to(login_path)
    end
  end

  describe "GET /staff/claims/:id" do
    it "allows staff to review their facility's claim" do
      sign_in(staff_user)
      get staff_claim_path(pending_claim)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Lost Book")
      expect(response.body).to include("John Doe")
    end

    it "prevents staff from reviewing another facility's claim" do
      sign_in(staff_user)
      get staff_claim_path(pending_claim_sports)

      expect(response).to redirect_to(root_path)
    end
  end

  describe "PATCH /staff/claims/:id" do
    it "approves a claim and changes item to claim_pending" do
      sign_in(staff_user)

      patch staff_claim_path(pending_claim), params: { claim_action: "approve" }

      pending_claim.reload
      expect(pending_claim.status).to eq("approved")
      expect(pending_claim.reviewer).to eq(staff_user)
      expect(pending_claim.item.reload.status).to eq("claim_pending")
      expect(response).to redirect_to(staff_claims_path)
    end

    it "rejects a pending claim and returns item to available" do
      sign_in(staff_user)

      patch staff_claim_path(pending_claim), params: { claim_action: "reject" }

      expect(pending_claim.reload.status).to eq("rejected")
      expect(pending_claim.item.reload.status).to eq("available")
    end

    it "cannot reject an already approved claim" do
      sign_in(staff_user)

      patch staff_claim_path(pending_claim), params: { claim_action: "approve" }
      pending_claim.reload
      expect(pending_claim.status).to eq("approved")
      expect(pending_claim.item.reload.status).to eq("claim_pending")

      # Trying to reject an already-approved claim should not change state
      patch staff_claim_path(pending_claim), params: { claim_action: "reject" }
      expect(pending_claim.reload.status).to eq("approved")
      expect(pending_claim.item.reload.status).to eq("claim_pending")
    end

    it "creates an audit log when approving" do
      sign_in(staff_user)

      expect do
        patch staff_claim_path(pending_claim), params: { claim_action: "approve" }
      end.to change(AuditLog, :count).by(1)

      expect(AuditLog.last.action).to eq("claim_approved")
      expect(AuditLog.last.user).to eq(staff_user)
    end

    it "creates an audit log when rejecting" do
      sign_in(staff_user)

      patch staff_claim_path(pending_claim), params: { claim_action: "reject" }

      expect(AuditLog.last.action).to eq("claim_rejected")
    end

    it "prevents staff from approving another facility's claim" do
      sign_in(staff_user)

      patch staff_claim_path(pending_claim_sports), params: { claim_action: "approve" }

      expect(response).to redirect_to(root_path)
      expect(pending_claim_sports.reload.status).to eq("pending")
    end
  end
end
