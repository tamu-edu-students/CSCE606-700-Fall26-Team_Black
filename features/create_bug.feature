# User Story 2: As a developer, I want to report a bug with a description, priority, type, and steps to replicate so that others can reproduce it.
# User Story 6: As a developer, I want a clear error when I submit a bug missing required fields so that reports are always actionable.
Feature: Creating projects
  As a user
  I want to report a bug
  So that other people can track and work to fix it

  Background:
    Given I am logged in

  Scenario: Creating a bug
    Given I am an "developer" on a project named "Project"
    When I visit the project "Project"
    When I create a bug named "New Bug" with description "Something", replication "Steps", priority "urgent", and status "open"
    Then I should see "Bug created."
    And I should see "New Bug"

  Scenario: Viewing the bugs in a project
    Given a bug titled "Visible bug" exists
    When I visit the bug list for its project
    Then I should see "Bugs in Project"
    And I should see "Visible bug"

  Scenario: Creating a bug without a name
    Given I am an "developer" on a project named "Project"
    When I visit the project "Project"
    When I create a bug named "" with description "Something", replication "Steps", priority "urgent", and status "open"
    Then I should see "Title can't be blank"

  Scenario: Creating a bug without a description
    Given I am an "developer" on a project named "Project"
    When I visit the project "Project"
    When I create a bug named "New Bug" with description "", replication "Steps", priority "urgent", and status "open"
    Then I should see "Description can't be blank"

  Scenario: Creating a bug without replication steps
    Given I am an "developer" on a project named "Project"
    When I visit the project "Project"
    When I create a bug named "New Bug" with description "Something", replication "", priority "urgent", and status "open"
    Then I should see "Replication can't be blank"

  Scenario: Creating a bug without a priority
    Given I am an "developer" on a project named "Project"
    When I visit the project "Project"
    When I create a bug named "New Bug" with description "Something", replication "Steps", priority "", and status "open"
    Then I should see "Priority can't be blank"

 Scenario: Creating a bug without a status
    Given I am an "developer" on a project named "Project"
    When I visit the project "Project"
    When I create a bug named "New Bug" with description "Something", replication "Steps", priority "urgent", and status ""
    Then I should see "Status can't be blank"