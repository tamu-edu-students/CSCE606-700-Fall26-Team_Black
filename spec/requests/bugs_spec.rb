require 'rails_helper'

RSpec.describe "Bugs", type: :request do
  describe "GET /projects/:project_id/bugs" do
    it "returns http success" do
      project = create(:project)
      sign_in create(:membership, project:).user

      get project_bugs_path(project)

      expect(response).to have_http_status(:success)
    end

    it "is not found for users who are not in the project" do
      project = create(:project)
      sign_in create(:user)

      get project_bugs_path(project)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /projects/:project_id/bugs" do
    it "does not let a non-member create a bug" do
      project = create(:project)
      sign_in create(:user)

      expect {
        post project_bugs_path(project), params: {
          bug: { title: "x", description: "x", replication: "x", priority: "low" }
        }
      }.not_to change(Bug, :count)

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "touching the project" do
    it "updates the project's updated_at when a bug is added" do
      project = create(:project)
      project.update_column(:updated_at, 1.day.ago)

      expect { create(:bug, project:) }.to change { project.reload.updated_at }
    end
  end
end
