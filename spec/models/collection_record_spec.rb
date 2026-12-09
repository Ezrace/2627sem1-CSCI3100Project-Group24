require "rails_helper"

RSpec.describe CollectionRecord, type: :model do
  let(:library) do
    Facility.create!(
      name: "Library",
      location: "Campus"
    )
  end

  let(:sports_centre) do
    Facility.create!(
      name: "Sports Centre",
      location: "Campus"
    )
  end

  let(:claimant) do
    User.create!(
      name: "Claimant",
      email: "claimant@example.com",
      password: "Password123!",
      role: "claimant"
    )
  end

  let(:staff) do
    User.create!(
      name: "Library Staff",
      email: "staff@example.com",
      password: "Password123!",
      role: "staff",
      facility: library
    )
  end

  let(:item) do
    Item.create!(
      title: "Umbrella",
      description: "Found near the entrance",
      category: "Accessories",
      found_at: Time.current,
      facility: library
    )
  end

  let(:claim) do
    Claim.create!(
      item: item,
      user: claimant,
      contact_details: "claimant@example.com",
      evidence: "Synthetic evidence",
      status: "approved"
    )
  end

  it "allows collection by authorized facility staff" do
    record = CollectionRecord.new(
      claim: claim,
      staff: staff,
      collected_at: Time.current
    )

    expect(record).to be_valid
  end

  it "rejects collection by staff from another facility" do
    staff.update!(facility: sports_centre)

    record = CollectionRecord.new(
      claim: claim,
      staff: staff,
      collected_at: Time.current
    )

    expect(record).not_to be_valid
  end

  it "rejects collection of an unapproved claim" do
    claim.update!(status: "pending")

    record = CollectionRecord.new(
      claim: claim,
      staff: staff,
      collected_at: Time.current
    )

    expect(record).not_to be_valid
  end
end
