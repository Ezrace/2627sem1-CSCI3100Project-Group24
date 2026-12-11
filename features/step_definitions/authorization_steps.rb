When("I visit the staff items page") do
  pending "Connect this step to the staff item index route once it exists."
end

When("I visit the new found item page") do
  pending "Connect this step to the staff new-item route once it exists."
end

When("I attempt to edit {string}") do |_title|
  pending "Visit the staff edit route for the named item once it exists."
end

When("I visit the administrator users page") do
  pending "Connect this step to the administrator users route once it exists."
end

Then("I should be redirected to the login page") do
  expect(page).to have_current_path(login_path)
  expect(page).to have_text("Please log in first.")
end

Then("I should be denied access") do
  expect(page).to have_text("Access denied.")
end