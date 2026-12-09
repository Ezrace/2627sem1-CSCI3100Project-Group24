require "rails_helper"

RSpec.describe Facility, type: :model do
  it "is valid with a name and location" do
    facility = Facility.new(
      name: "Library",
      location: "Central Campus"
    )

    expect(facility).to be_valid
  end

  it "requires a name" do
    facility = Facility.new(
      location: "Central Campus"
    )

    expect(facility).not_to be_valid
  end

  it "rejects duplicate names" do
    Facility.create!(
      name: "Library",
      location: "Central Campus"
    )

    duplicate = Facility.new(
      name: "Library",
      location: "Other Campus"
    )

    expect(duplicate).not_to be_valid
  end
end
