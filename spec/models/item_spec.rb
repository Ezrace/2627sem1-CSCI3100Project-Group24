require "rails_helper"

RSpec.describe Item, type: :model do
  let!(:library) do
    Facility.create!(
      name: "Library",
      location: "Central Campus"
    )
  end

  let!(:sports_centre) do
    Facility.create!(
      name: "Sports Centre",
      location: "Sports Complex"
    )
  end

  let!(:earbuds) do
    Item.create!(
      title: "Wireless Earbuds",
      description: "Found in the library",
      category: "Electronics",
      found_at: Time.current,
      facility: library
    )
  end

  let!(:bottle) do
    Item.create!(
      title: "Water Bottle",
      description: "Found on the basketball court",
      category: "Personal Items",
      found_at: Time.current,
      facility: sports_centre
    )
  end

  it "defaults to available status" do
    expect(earbuds.status).to eq("available")
  end

  it "rejects invalid statuses" do
    earbuds.status = "invalid"

    expect(earbuds).not_to be_valid
  end

  it "requires a title" do
    earbuds.title = nil

    expect(earbuds).not_to be_valid
  end

  it "searches by keyword" do
    expect(Item.search(keyword: "earbuds"))
      .to include(earbuds)

    expect(Item.search(keyword: "earbuds"))
      .not_to include(bottle)
  end

  it "supports case-insensitive search" do
    expect(Item.search(keyword: "EARBUDS"))
      .to include(earbuds)
  end

  it "filters by facility" do
    expect(Item.search(facility_id: library.id))
      .to contain_exactly(earbuds)
  end

  it "filters by category" do
    expect(Item.search(category: "Electronics"))
      .to contain_exactly(earbuds)
  end
end
