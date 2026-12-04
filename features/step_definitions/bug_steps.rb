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
  visit project_bug_path(project, bug)
  select new_status.humanize, from: "Status"
  click_button "Change status"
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

Given("another user submitted a bug titled {string} to project {string}") do |title, project_name|
  project = @user.projects.find_by!(name: project_name)
  @bug = create(:bug, title:, project:, user: create(:user))
end

When("I visit the bug list for its project") do
  visit project_bugs_path(@bug.project)
end

When("I update the bug title to {string}") do |title|
  visit project_bug_path(@bug.project, @bug)
  click_link "Edit"
  fill_in "Title", with: title
  click_button "Update bug"
end

When("I close the bug and then try reopening it") do
  visit project_bug_path(@bug.project, @bug)
  select "Closed", from: "Status"
  click_button "Change status"

  visit edit_project_bug_path(@bug.project, @bug)
  select "Open", from: "Status"
  click_button "Update bug"
end

When("I submit a title change to {string}") do |title|
  page.driver.submit(
    :patch,
    project_bug_path(@bug.project, @bug),
    { bug: { title: } }
  )
end

Then("the bug title should remain {string}") do |title|
  expect(@bug.reload.title).to eq(title)
end

Then("the bug should remain closed") do
  expect(@bug.reload.status).to eq("closed")
end
