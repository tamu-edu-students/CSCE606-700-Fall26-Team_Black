# User Story 3: As a developer, I want to move my assigned bug through allowed statuses so that the team sees progress.
Feature: Editing bugs
  As a user
  I want to edit a bug
  So that it can accurately reflect the current issue

  Background:
    Given I am logged in

  Scenario: Changing a bugs status
    Given I am an "admin" on a project named "Project"
    When I change the status of the bug "New Bug" from "open" to "closed"
    Then I should see "Status changed."

  Scenario: Changing a bugs priority
    Given I am an "admin" on a project named "Project"
    When I change the priority of the bug "New Bug" from "urgent" to "high"
    Then I should see "Priority changed."

  Scenario: Updating my bug details
    Given a bug titled "New Bug" exists
    When I update the bug title to "Updated bug"
    Then I should see "Bug updated."
    And I should see "Updated bug"

  Scenario: Rejecting an update with a blank title
    Given a bug titled "New Bug" exists
    When I update the bug title to ""
    Then I should see "Title can't be blank"

  Scenario: A closed bug cannot be reopened
    Given a bug titled "New Bug" exists
    When I close the bug and then try reopening it
    Then I should see "A closed bug's status can't be changed."
    And the bug should remain closed

  Scenario: An admin cannot edit another user's bug details
    Given I am an "admin" on a project named "Project"
    And another user submitted a bug titled "New Bug" to project "Project"
    When I submit a title change to "Unauthorized title"
    Then I should see "You don't have permission to edit this bug."
    And the bug title should remain "New Bug"