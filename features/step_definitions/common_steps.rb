module LostAndFoundSteps
  TEST_PASSWORD = "DemoOnly123!"

  def test_facility(name)
    Facility.find_or_create_by!(name: name) do |facility|
      facility.location = name
    end
  end

  def sign_in_through_form(email, password)
    visit login_path
    fill_in "Email", with: email
    fill_in "Password", with: password
    click_button "Login"
  end

  def test_item(title)
    Item.find_by!(title: title)
  end

  def test_claimant
    User.find_by!(email: "claimant@example.com")
  end
end

World(LostAndFoundSteps)

Given("the demonstration accounts exist") do
  accounts = [
    [ "Demo Claimant", "claimant@example.com", "claimant", nil ],
    [ "Library Staff", "library.staff@example.com", "staff", "University Library" ],
    [ "Sports Staff", "sports.staff@example.com", "staff", "Sports Centre" ],
    [ "Demo Admin", "admin@example.com", "admin", nil ]
  ]

  accounts.each do |name, email, role, facility_name|
    user = User.find_or_initialize_by(email: email)
    user.update!(
      name: name,
      role: role,
      facility: facility_name && test_facility(facility_name),
      password: LostAndFoundSteps::TEST_PASSWORD
    )
  end
end

Given("the lost and found system contains sample items") do
  items = [
    [ "Black Wireless Earbuds", "Electronics", "University Library" ],
    [ "Blue Umbrella", "Accessories", "University Library" ],
    [ "Sports Jacket", "Clothing", "Sports Centre" ]
  ]

  items.each do |title, category, facility_name|
    item = Item.find_or_initialize_by(title: title)
    item.update!(
      description: "A found item handed in at #{facility_name}.",
      category: category,
      facility: test_facility(facility_name),
      found_at: 1.day.ago,
      status: "available"
    )
  end
end

Then("I should see {string}") do |text|
  expect(page).to have_text(text)
end

Then("I should not see {string}") do |text|
  expect(page).to have_no_text(text)
end
