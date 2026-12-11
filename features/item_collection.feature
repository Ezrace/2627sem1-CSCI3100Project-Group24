Feature: Confirm item collection
  As a facility staff member
  I want to record successful item collection
  So that collected items cannot be claimed again

  Background:
    Given the demonstration accounts exist
    And the lost and found system contains sample items
    And an approved claim exists for "Black Wireless Earbuds"
    And I am logged in as "library.staff@example.com"

  Scenario: Confirm collection of an approved item
    When I confirm collection of "Black Wireless Earbuds"
    Then the item "Black Wireless Earbuds" should have status "collected"
    And a collection record should exist for the claim