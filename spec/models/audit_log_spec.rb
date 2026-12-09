require "rails_helper"

RSpec.describe AuditLog, type: :model do
  let(:facility) do
    Facility.create!(
      name: "Library",
      location: "Campus"
    )
  end

  let(:staff) do
    User.create!(
      name: "Library Staff",
      email: "staff@example.com",
      password: "Password123!",
      role: "staff",
      facility: facility
    )
  end

  let(:item) do
    Item.create!(
      title: "Umbrella",
      description: "Found near the entrance",
      category: "Accessories",
      found_at: Time.current,
      facility: facility
    )
  end

  it "records a valid action" do
    log = AuditLog.new(
      user: staff,
      item: item,
      action: "claim_approved",
      details: "Claim approved"
    )

    expect(log).to be_valid
  end

  it "rejects invalid actions" do
    log = AuditLog.new(
      user: staff,
      item: item,
      action: "invalid"
    )

    expect(log).not_to be_valid
  end
end
