require "rails_helper"

RSpec.describe "Staff Collections", type: :request do
  let!(:library) do
    Facility.create!(name: "University Library", location: "Central Campus")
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

  let!(:claimant_user) do
    User.create!(
      name: "Claimant",
      email: "claimant@example.com",
      password: "Password123!",
      role: "claimant"
    )
  end

  let!(:item) do
    Item.create!(
      title: "Lost Book",
      description: "Found near circulation desk",
      category: "Books",
      found_at: Time.current,
      facility: library,
      status: "available"
    )
  end

  let!(:approved_claim) do
    Claim.create!(
      item: item,
      user: claimant_user,
      contact_details: "John Doe, john@example.com",
      evidence: "I lost this book.",
      status: "approved",
      reviewer: staff_user,
      reviewed_at: Time.current
    )
  end

  def sign_in(user)
    post login_path, params: { email: user.email, password: "Password123!" }
    follow_redirect! if response.redirect?
  end

  describe "POST /staff/collections" do
    it "records collection for an approved claim" do
      sign_in(staff_user)

      expect do
        post staff_collections_path(claim_id: approved_claim.id)
      end.to change(CollectionRecord, :count).by(1)

      expect(approved_claim.item.reload.status).to eq("collected")
      expect(CollectionRecord.last.claim).to eq(approved_claim)
      expect(CollectionRecord.last.staff).to eq(staff_user)
      expect(response).to redirect_to(staff_claims_path)
    end

    it "creates an audit log for collection" do
      sign_in(staff_user)

      expect do
        post staff_collections_path(claim_id: approved_claim.id)
      end.to change(AuditLog, :count).by(1)

      expect(AuditLog.last.action).to eq("item_collected")
    end

    it "rejects collection for a non-approved claim" do
      other_item = Item.create!(
        title: "Lost Umbrella",
        description: "Black umbrella near entrance",
        category: "Personal Items",
        found_at: Time.current,
        facility: library,
        status: "available"
      )

      pending_claim = Claim.create!(
        item: other_item,
        user: claimant_user,
        contact_details: "John Doe, john@example.com",
        evidence: "I lost this umbrella.",
        status: "pending"
      )

      sign_in(staff_user)

      expect do
        post staff_collections_path(claim_id: pending_claim.id)
      end.not_to change(CollectionRecord, :count)

      expect(response).to redirect_to(staff_claim_path(pending_claim))
    end

    it "rejects duplicate collection for the same claim" do
      CollectionRecord.create!(
        claim: approved_claim,
        staff: staff_user,
        collected_at: Time.current
      )

      sign_in(staff_user)

      expect do
        post staff_collections_path(claim_id: approved_claim.id)
      end.not_to change(CollectionRecord, :count)

      expect(response).to redirect_to(staff_claim_path(approved_claim))
    end
  end
end
