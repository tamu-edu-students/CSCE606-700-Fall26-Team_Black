require "rails_helper"

RSpec.describe "bugs/show.html.erb", type: :view do
  let(:project) { create(:project) }
  let(:submitter) { create(:user) }
  let(:bug) do
    create(:bug, project:, user: submitter, status: "open",
                 description: "Details", replication: "Steps")
  end

  before do
    assign(:project, project)
    assign(:bug, bug)
    assign(:comments, [])
  end

  it "shows status controls to the submitter" do
    allow(view).to receive(:current_user).and_return(submitter)
    render

    expect(rendered).to include("Change status")
  end

  it "does not show status controls to an admin" do
    admin = create(:membership, project:, role: "admin").user
    allow(view).to receive(:current_user).and_return(admin)
    render

    expect(rendered).not_to include("Change status")
  end

  it "does not show status controls for a closed bug" do
    bug.update!(status: "closed")
    allow(view).to receive(:current_user).and_return(submitter)
    render

    expect(rendered).not_to include("Change status")
  end
end
