Feature: Manage found items
  As a facility staff member
  I want to register found property
  So that claimants can search for their belongings

  Background:
    Given the demonstration accounts exist
    And I am logged in as "library.staff@example.com"

  Scenario: Register a newly found item
    When I visit the new found item page
    And I register a found item named "Silver Calculator"
    Then "Silver Calculator" should belong to "University Library"
    And the item "Silver Calculator" should have status "available"

  Scenario: View items in the assigned facility
    Given the lost and found system contains sample items
    When I visit the staff items page
    Then I should see "Black Wireless Earbuds"
    And I should not see "Sports Jacket"