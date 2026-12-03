When('I create a bug named {string} with description {string}, replication {string}, priority {string}, and status {string}') do |name, description, replication, priority, status|
  step %(I visit the project "#{name}")
  click_link "New bug"
  fill_in "Name", with: name
  fill_in "Description", with: description
  fill_in "Replication", with: replication
  fill_in "Priority", with: priority
  fill_in "Status", with: status
  click_button "Create bug"
end

When('I change the status of the bug {string} from {string} to {string}') do |string, string2, string3|
  project = Project.find_by!(name: "Project")
  bug = Bug.find_or_create_by!(title: string, project:, user: @user) do |new_bug|
      new_bug.description = "Something"
      new_bug.replication = "Steps"
      new_bug.priority = "urgent"
      new_bug.status = string2
  end

  visit project_bug_path(project, bug)
  select string3.capitalize, from: "Status"
  click_button "Change status"
end

When('I change the priority of the bug {string} from {string} to {string}') do |string, string2, string3|
  project = Project.find_by!(name: "Project")
  bug = Bug.find_or_create_by!(title: string, project:, user: @user) do |new_bug|
      new_bug.description = "Something"
      new_bug.replication = "Steps"
      new_bug.priority = string2
      new_bug.status = "open"
  end

  visit edit_project_bug_path(project, bug)
  select string3.capitalize, from: "Priority"
  click_button "Save Bug"
end
