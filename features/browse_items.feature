Feature: Browse and search found items
  As a person who has lost an item
  I want to search for found property
  So that I can recover my belongings

  Background:
    Given the lost and found system contains sample items

  Scenario: Browse available found items
    When I visit the homepage
    Then I should see "Black Wireless Earbuds"
    And I should see "Blue Umbrella"

  Scenario: Search for a specific item
    When I visit the homepage
    And I search for "Earbuds"
    Then I should see "Black Wireless Earbuds"
    And I should not see "Blue Umbrella"

  Scenario: Search for a nonexistent item
    When I visit the homepage
    And I search for "Nonexistent Laptop"
    Then I should not see "Black Wireless Earbuds"
    And I should not see "Blue Umbrella"