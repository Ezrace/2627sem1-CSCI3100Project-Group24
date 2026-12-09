require "rails_helper"

RSpec.describe Claim, type: :model do
  let(:facility) do
    Facility.create!(
      name: "Library",
      location: "Central Campus"
    )
  end

  let(:user) do
    User.create!(
      name: "Claimant",
      email: "claimant@example.com",
      password: "Password123!",
      role: "claimant"
    )
  end

  let(:item) do
    Item.create!(
      title: "Wireless Earbuds",
      description: "Found in the library",
      category: "Electronics",
      found_at: Time.current,
      facility: facility
    )
  end

  let(:attributes) do
    {
      item: item,
      user: user,
      contact_details: "claimant@example.com",
      evidence: "Synthetic ownership evidence"
    }
  end

  it "creates a valid pending claim" do
    claim = Claim.new(attributes)

    expect(claim).to be_valid
    expect(claim.status).to eq("pending")
  end

  it "requires ownership evidence" do
    claim = Claim.new(
      attributes.merge(evidence: "")
    )

    expect(claim).not_to be_valid
  end

  it "requires contact details" do
    claim = Claim.new(
      attributes.merge(contact_details: "")
    )

    expect(claim).not_to be_valid
  end

  it "prevents claims for collected items" do
    item.update!(status: "collected")

    claim = Claim.new(attributes)

    expect(claim).not_to be_valid
  end

  it "prevents duplicate active claims" do
    Claim.create!(attributes)

    duplicate = Claim.new(attributes)

    expect(duplicate).not_to be_valid
  end
end
