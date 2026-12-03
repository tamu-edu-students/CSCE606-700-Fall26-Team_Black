require "rails_helper"

RSpec.describe Bug do
  it "exposes supported status options" do
    expect(Bug.status_options).to eq([
      [ "Open", "open" ],
      [ "In_progress", "in_progress" ],
      [ "Closed", "closed" ]
    ])
  end

  it "does not allow status authorization without a user" do
    bug = create(:bug, description: "Details", replication: "Steps")

    expect(bug.status_change_allowed_by?(nil)).to be(false)
  end

  it "allows only the bug submitter to edit bug fields" do
    submitter = create(:user)
    bug = create(:bug, user: submitter, description: "Details", replication: "Steps")
    other = create(:user)

    expect(bug.editable_by?(submitter)).to be(true)
    expect(bug.editable_by?(other)).to be(false)
  end

  it "allows a bug submitter to change status while open" do
    submitter = create(:user)
    bug = create(:bug, user: submitter, description: "Details", replication: "Steps")

    expect(bug.status_change_allowed_by?(submitter)).to be(true)
  end

  it "allows the project owner to change status" do
    project = create(:project)
    bug = create(:bug, project:, description: "Details", replication: "Steps")

    expect(bug.status_change_allowed_by?(project.owner)).to be(true)
  end

  it "allows a project manager to change status" do
    project = create(:project)
    manager = create(:membership, project:, role: "manager").user
    bug = create(:bug, project:, description: "Details", replication: "Steps")

    expect(bug.status_change_allowed_by?(manager)).to be(true)
  end

  it "does not allow an admin or developer to change another user's status" do
    project = create(:project)
    admin = create(:membership, project:, role: "admin").user
    developer = create(:membership, project:, role: "developer").user
    bug = create(:bug, project:, description: "Details", replication: "Steps")

    expect(bug.status_change_allowed_by?(admin)).to be(false)
    expect(bug.status_change_allowed_by?(developer)).to be(false)
  end

  it "prevents a closed bug's status from changing" do
    project = create(:project)
    bug = create(:bug, project:, user: project.owner, status: "closed", description: "Details", replication: "Steps")

    expect(bug.update(status: "open")).to be(false)
    expect(bug.reload.status).to eq("closed")
    expect(bug.errors[:status]).to include("can't be changed after the bug is closed")
  end
end
