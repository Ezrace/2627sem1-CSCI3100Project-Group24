Feature: Review ownership claims
  As a facility staff member
  I want to approve or reject ownership claims
  So that items are returned to their rightful owners

  Background:
    Given the demonstration accounts exist
    And the lost and found system contains sample items
    And a pending claim exists for "Black Wireless Earbuds"
    And I am logged in as "library.staff@example.com"

  Scenario: Approve a valid claim
    When I approve the claim for "Black Wireless Earbuds"
    Then the claim should have status "approved"
    And the item "Black Wireless Earbuds" should have status "claim_pending"

  Scenario: Reject an invalid claim
    When I reject the claim for "Black Wireless Earbuds"
    Then the claim should have status "rejected"
    And the item "Black Wireless Earbuds" should have status "available"