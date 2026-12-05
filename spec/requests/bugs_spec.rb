require 'rails_helper'

RSpec.describe "Bugs", type: :request do
  describe "GET /projects/:project_id/bugs" do
    it "returns http success" do
      project = create(:project)
      sign_in create(:user)

      get project_bugs_path(project)

      expect(response).to have_http_status(:success)
    end
  end
end
