Feature: User authentication
  As a registered user
  I want to securely log in and log out
  So that I can access my account

  Background:
    Given the demonstration accounts exist

  Scenario: Successful claimant login
    When I log in as "claimant@example.com"
    Then I should see "Demo Claimant"
    And I should see "My Claims"

  Scenario: Login with an incorrect password
    When I log in with email "claimant@example.com" and password "wrongpassword"
    Then I should see "Invalid email or password."

  Scenario: Successful staff login
    When I log in as "library.staff@example.com"
    Then I should see "Staff Dashboard"
    And I should see "Manage Items"

  Scenario: Successful logout
    Given I am logged in as "claimant@example.com"
    When I log out
    Then I should see "Login"
    And I should not see "My Claims"