require 'rails_helper'

# Specs in this file have access to a helper object that includes
# the BugsHelper. For example:
#
# describe BugsHelper do
#   describe "string concat" do
#     it "concats two strings with spaces" do
#       expect(helper.concat_strings("this","that")).to eq("this that")
#     end
#   end
# end
RSpec.describe BugsHelper, type: :helper do
  describe "#priority_badge" do
    it "renders the humanized priority and its CSS class" do
      result = helper.priority_badge(build(:bug, priority: "urgent"))

      expect(result).to include("Urgent")
      expect(result).to include("badge priority-urgent")
    end
  end

  describe "#status_badge" do
    it "renders the humanized status and its CSS class" do
      result = helper.status_badge(build(:bug, status: "in_progress"))

      expect(result).to include("In progress")
      expect(result).to include("badge status-in_progress")
    end
  end
end
