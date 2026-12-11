Feature: Role-based access control
  As a system administrator
  I want to restrict access to protected functionality
  So that private information remains secure

  Background:
    Given the demonstration accounts exist
    And the lost and found system contains sample items

  Scenario: Guest cannot access staff management
    When I visit the staff items page
    Then I should be redirected to the login page

  Scenario: Claimant cannot register found items
    Given I am logged in as "claimant@example.com"
    When I visit the new found item page
    Then I should be denied access

  Scenario: Staff cannot edit items from another facility
    Given I am logged in as "library.staff@example.com"
    When I attempt to edit "Sports Jacket"
    Then I should be denied access

  Scenario: Staff cannot access administrator management
    Given I am logged in as "library.staff@example.com"
    When I visit the administrator users page
    Then I should be denied access