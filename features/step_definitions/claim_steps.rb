module ClaimAcceptanceSteps
  def submit_claim_form(evidence)
    click_link "Submit Claim"
    fill_in "Contact Details", with: "claimant@example.com"
    fill_in "Ownership Evidence", with: evidence
    click_button "Submit Claim"
  end

  def create_existing_claim(title, status)
    item = test_item(title)
    Claim.transaction do
      @claim = Claim.create!(
        user: test_claimant,
        item: item,
        contact_details: "claimant@example.com",
        evidence: "The case has my initials inside the lid.",
        status: status
      )
      item.update!(status: "claim_pending")
    end
  end
end

World(ClaimAcceptanceSteps)

When("I submit a claim with valid contact details and evidence") do
  submit_claim_form("The case has my initials inside the lid.")
  expect(page).to have_current_path(claims_path)
end

When("I submit a claim without evidence") do
  submit_claim_form("")
  expect(page).to have_field("Ownership Evidence")
end

Then("I should have a pending claim for {string}") do |title|
  claims = test_claimant.claims.where(item: test_item(title), status: "pending")
  expect(claims.count).to eq(1)
end

Then("I should not have a claim for {string}") do |title|
  expect(test_claimant.claims.exists?(item: test_item(title))).to be(false)
end

Given("I have submitted a claim for {string}") do |title|
  create_existing_claim(title, "pending")
end

When("I visit My Claims") do
  click_link "My Claims"
  expect(page).to have_current_path(claims_path)
end

Given("a pending claim exists for {string}") do |title|
  create_existing_claim(title, "pending")
end

Given("an approved claim exists for {string}") do |title|
  create_existing_claim(title, "approved")
end

When("I approve the claim for {string}") do |title|
  expect(@claim.item.title).to eq(title)
  visit staff_claim_path(@claim)
  click_button "Approve"
end

When("I reject the claim for {string}") do |title|
  expect(@claim.item.title).to eq(title)
  visit staff_claim_path(@claim)
  click_button "Reject"
end

When("I confirm collection of {string}") do |title|
  expect(@claim.item.title).to eq(title)
  visit staff_claim_path(@claim)
  click_button "Record Collection"
end

Then("the claim should have status {string}") do |status|
  expect(@claim.reload.status).to eq(status)
end

Then("a collection record should exist for the claim") do
  expect(CollectionRecord.exists?(claim_id: @claim.id)).to be(true)
end
