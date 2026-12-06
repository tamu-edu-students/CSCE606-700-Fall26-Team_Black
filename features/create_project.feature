# User Story 4: As an administrator, I want to create a project and invite members with roles so that my team has a shared workspace.
Feature: Creating projects
  As a user
  I want to create a project
  So that I can track bugs and their status

  Background:
    Given I am logged in

  Scenario: Creating a project
    When I create a project named "Bug Tracker"
    Then I should see "Project created."
    And I should be listed as an "admin" of the project

  Scenario: A new project appears on my dashboard
    When I create a project named "Bug Tracker"
    And I go to my dashboard
    Then I should see "Bug Tracker"

  Scenario: My projects page lists projects I belong to
    Given I own a project named "Owned"
    And I am a "developer" on a project named "Shared"
    And a project named "Private" belongs to another user
    When I visit my projects page
    Then I should see "Owned"
    And I should see "Shared"
    And I should not see "Private"

  Scenario: My projects page shows an empty state
    When I visit my projects page
    Then I should see "No projects yet."

  Scenario: A user cannot view a project they do not belong to
    Given a project named "Private" belongs to another user
    When I visit the project "Private"
    Then I should see "The page you were looking for doesn't exist."

  Scenario: Creating a project without a name
    When I create a project named ""
    Then I should see "Name can't be blank"
