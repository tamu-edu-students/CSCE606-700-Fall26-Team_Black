require "rails_helper"

RSpec.describe BugsController, type: :controller do
  include Devise::Test::ControllerHelpers

  render_views

  let(:project) { create(:project) }
  let(:user) { create(:membership, project:).user }

  before do
    sign_in user
  end

  describe "GET #new" do
    it "renders the new bug form for the project" do
      get :new, params: { project_id: project.id }

      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST #create" do
    let(:valid_attributes) do
      {
        title: "Broken login",
        description: "Login fails.",
        replication: "Open the login page.",
        priority: "high",
        status: "open"
      }
    end

    it "creates a bug for the project and attributes it to the current user" do
      expect do
        post :create, params: { project_id: project.id, bug: valid_attributes }
      end.to change(Bug, :count).by(1)

      bug = Bug.order(:id).last
      expect(bug.project).to eq(project)
      expect(bug.user).to eq(user)
      expect(response).to redirect_to(project_bug_path(project, bug))
      expect(flash[:notice]).to eq("Bug created.")
    end

    it "renders the form with validation errors when creation fails" do
      post :create, params: { project_id: project.id, bug: valid_attributes.merge(title: "") }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Title can&#39;t be blank")
    end
  end

  describe "GET #show" do
    it "loads a project's bug and its comments" do
      bug = create(:bug, project:)
      create(:comment, bug:)

      get :show, params: { project_id: project.id, id: bug.id }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(bug.title, "I can reproduce this")
    end
  end

  describe "PATCH #update" do
    let(:bug) { create(:bug, project:, user:) }

    it "reports a status change" do
      patch :update, params: { project_id: project.id, id: bug.id, bug: { status: "closed" } }

      expect(bug.reload.status).to eq("closed")
      expect(flash[:notice]).to eq("Status changed.")
    end

    it "reports a priority change" do
      patch :update, params: { project_id: project.id, id: bug.id, bug: { priority: "high" } }

      expect(bug.reload.priority).to eq("high")
      expect(flash[:notice]).to eq("Priority changed.")
    end

    it "uses a general notice for other updates" do
      patch :update, params: { project_id: project.id, id: bug.id, bug: { title: "Updated title" } }

      expect(bug.reload.title).to eq("Updated title")
      expect(flash[:notice]).to eq("Bug updated.")
    end

    it "renders the edit form with validation errors when the update fails" do
      patch :update, params: { project_id: project.id, id: bug.id, bug: { title: "" } }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Title can&#39;t be blank")
    end
  end
end
