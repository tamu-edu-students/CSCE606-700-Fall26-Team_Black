require "rails_helper"

RSpec.describe Project do
  it "does not allow status authority without a user" do
    expect(create(:project).status_change_allowed_by?(nil)).to be(false)
  end

  it "requires a name and an owner" do
    project = Project.new

    expect(project).not_to be_valid
    expect(project.errors[:name]).to include("can't be blank")
    expect(project.errors[:owner]).to include("must exist")
  end

  it "exposes users through memberships" do
    project = create(:project)
    member = create(:membership, project:).user

    expect(project.users).to include(project.owner, member)
  end

  it "allows only the owner or a manager to change bug status" do
    project = create(:project)
    manager = create(:membership, project:, role: "manager").user
    admin = create(:membership, project:, role: "admin").user
    developer = create(:membership, project:, role: "developer").user

    expect(project.status_change_allowed_by?(project.owner)).to be(true)
    expect(project.status_change_allowed_by?(manager)).to be(true)
    expect(project.status_change_allowed_by?(admin)).to be(false)
    expect(project.status_change_allowed_by?(developer)).to be(false)
  end
end
