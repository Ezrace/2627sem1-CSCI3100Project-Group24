When("I log in as {string}") do |email|
  sign_in_through_form(email, LostAndFoundSteps::TEST_PASSWORD)
end

Given("I am logged in as {string}") do |email|
  user = User.find_by!(email: email)
  sign_in_through_form(email, LostAndFoundSteps::TEST_PASSWORD)
  expect(page).to have_text(user.name)
  expect(page).to have_button("Logout")
end

When("I log in with email {string} and password {string}") do |email, password|
  sign_in_through_form(email, password)
end

When("I log out") do
  click_button "Logout"
end
