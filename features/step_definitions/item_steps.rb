When("I visit the homepage") do
  visit root_path
end

When("I search for {string}") do |keyword|
  fill_in "Keyword", with: keyword
  click_button "Search"
end

When("I open the item {string}") do |title|
  visit items_path
  within(find("tr", text: title)) do
    click_link "View details"
  end
  expect(page).to have_current_path(item_path(test_item(title)))
end

Then("the item {string} should have status {string}") do |title, status|
  expect(test_item(title).status).to eq(status)
end

Then("{string} should belong to {string}") do |title, facility_name|
  expect(test_item(title).facility.name).to eq(facility_name)
end

When("I register a found item named {string}") do |title|
  fill_in "Item Title", with: title
  fill_in "Description", with: "Handed in at the library desk."
  fill_in "Category", with: "Electronics"
  fill_in "Date Found", with: "2026-12-01T12:00"
  click_button "Create Item"
end
