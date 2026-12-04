When('I create a bug named {string} with description {string}, replication {string}, priority {string}, and status {string}') do |title, description, replication, priority, status|
  click_link "New bug"
  fill_in "Title", with: title
  fill_in "Description", with: description
  fill_in "Replication", with: replication
  select priority.humanize, from: "Priority"
  select status.humanize, from: "Status"
  click_button "Create bug"
end

When('I change the status of the bug {string} from {string} to {string}') do |title, current_status, new_status|
  project = @user.projects.find_by!(name: "Project")
  bug = create(:bug, title:, status: current_status, project:, user: @user)
  visit edit_project_bug_path(project, bug)
  select new_status.humanize, from: "Status"
  click_button "Update bug"
  expect(bug.reload.status).to eq(new_status)
end

When('I change the priority of the bug {string} from {string} to {string}') do |title, current_priority, new_priority|
  project = @user.projects.find_by!(name: "Project")
  bug = create(:bug, title:, priority: current_priority, project:, user: @user)
  visit edit_project_bug_path(project, bug)
  select new_priority.humanize, from: "Priority"
  click_button "Update bug"
  expect(bug.reload.priority).to eq(new_priority)
end
