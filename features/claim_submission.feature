Feature: Submit ownership claims
  As a claimant
  I want to submit an ownership claim
  So that staff can verify my ownership

  Background:
    Given the demonstration accounts exist
    And the lost and found system contains sample items
    And I am logged in as "claimant@example.com"

  Scenario: Submit a valid ownership claim
    When I open the item "Black Wireless Earbuds"
    And I submit a claim with valid contact details and evidence
    Then the item "Black Wireless Earbuds" should have status "claim_pending"
    And I should have a pending claim for "Black Wireless Earbuds"

  Scenario: Submit a claim without evidence
    When I open the item "Black Wireless Earbuds"
    And I submit a claim without evidence
    Then the item "Black Wireless Earbuds" should have status "available"
    And I should not have a claim for "Black Wireless Earbuds"

  Scenario: View submitted claims
    Given I have submitted a claim for "Black Wireless Earbuds"
    When I visit My Claims
    Then I should see "Black Wireless Earbuds"
    And I should see "Pending"