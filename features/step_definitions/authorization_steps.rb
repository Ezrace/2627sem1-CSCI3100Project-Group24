When("I visit the staff items page") do
  visit staff_items_path
end

When("I visit the new found item page") do
  visit new_staff_item_path
end

When("I attempt to edit {string}") do |title|
  visit edit_staff_item_path(test_item(title))
end

When("I visit the administrator users page") do
  visit admin_users_path
end

Then("I should be redirected to the login page") do
  expect(page).to have_current_path(login_path)
  expect(page).to have_text("Please log in first.")
end

Then("I should be denied access") do
  expect(page).to have_current_path(root_path)
  expect(page).to have_text(/Access denied|only manage records from your own facility/i)
end
