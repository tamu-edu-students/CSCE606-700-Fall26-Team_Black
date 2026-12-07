require "rails_helper"

RSpec.describe "Bug status changes" do
  let(:project) { create(:project) }
  let(:submitter) { create(:membership, project:).user }
  let(:bug) do
    create(:bug, project:, user: submitter, status: "open",
                 description: "Details", replication: "Steps")
  end

  it "lets the bug submitter change status" do
    sign_in submitter

    patch project_bug_path(project, bug), params: { bug: { status: "in_progress" } }

    expect(bug.reload.status).to eq("in_progress")
  end

  it "lets the project owner change another user's bug status" do
    sign_in project.owner

    patch project_bug_path(project, bug), params: { bug: { status: "closed" } }

    expect(bug.reload.status).to eq("closed")
  end

  it "lets a project manager change status" do
    manager = create(:membership, project:, role: "manager").user
    sign_in manager

    patch project_bug_path(project, bug), params: { bug: { status: "closed" } }

    expect(bug.reload.status).to eq("closed")
  end

  it "does not let an admin change another user's bug status" do
    admin = create(:membership, project:, role: "admin").user
    sign_in admin

    patch project_bug_path(project, bug), params: { bug: { status: "closed" } }

    expect(bug.reload.status).to eq("open")
  end

  it "does not let a developer change another user's bug status" do
    developer = create(:membership, project:, role: "developer").user
    sign_in developer

    patch project_bug_path(project, bug), params: { bug: { status: "closed" } }

    expect(bug.reload.status).to eq("open")
  end

  it "does not let anyone reopen a closed bug" do
    bug.update!(status: "closed")
    sign_in project.owner

    patch project_bug_path(project, bug), params: { bug: { status: "open" } }

    expect(bug.reload.status).to eq("closed")
  end

  it "does not let the project owner edit another submitter's bug fields" do
    sign_in project.owner

    patch project_bug_path(project, bug), params: {
      bug: { title: "Owner changed title", status: "closed" }
    }

    expect(bug.reload.title).not_to eq("Owner changed title")
    expect(bug.reload.status).to eq("closed")
  end

  it "does not let a project manager edit another submitter's bug fields" do
    manager = create(:membership, project:, role: "manager").user
    sign_in manager

    patch project_bug_path(project, bug), params: {
      bug: { title: "Manager changed title", description: "Manager changed description" }
    }

    expect(bug.reload.title).not_to eq("Manager changed title")
    expect(bug.reload.description).not_to eq("Manager changed description")
  end

  it "lets the bug submitter edit fields and status" do
    sign_in submitter

    patch project_bug_path(project, bug), params: {
      bug: { title: "Submitter updated title", status: "closed" }
    }

    expect(bug.reload.title).to eq("Submitter updated title")
    expect(bug.reload.status).to eq("closed")
  end

  it "does not let a non-submitter open the general edit page" do
    sign_in project.owner

    get edit_project_bug_path(project, bug)

    expect(response).to have_http_status(:not_found)
  end

  it "rejects an unsupported status value" do
    sign_in submitter

    patch project_bug_path(project, bug), params: { bug: { status: "unknown" } }

    expect(response).to have_http_status(:unprocessable_entity)
    expect(bug.reload.status).to eq("open")
  end

  it "lets a submitter change only the status with a status success notice" do
    sign_in submitter

    patch project_bug_path(project, bug), params: { bug: { status: "in_progress" } }

    expect(flash[:notice]).to eq("Status changed.")
  end
end
