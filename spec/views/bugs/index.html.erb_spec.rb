require "rails_helper"

RSpec.describe "bugs/index.html.erb", type: :view do
  it "shows the project name and an empty state when there are no bugs" do
    project = create(:project, name: "Website")
    assign(:project, project)
    assign(:bugs, [])

    render

    expect(rendered).to include("Bugs in Website")
    expect(rendered).to include("No bugs have been submitted.")
    expect(rendered).to include(new_project_bug_path(project))
  end

  it "links to each bug and displays its status and priority" do
    project = create(:project, name: "Website")
    bug = create(:bug, title: "Broken login", project:)
    assign(:project, project)
    assign(:bugs, [ bug ])

    render

    expect(rendered).to include(project_bug_path(project, bug))
    expect(rendered).to include("Broken login")
    expect(rendered).to include("Open")
    expect(rendered).to include("Low")
  end
end
