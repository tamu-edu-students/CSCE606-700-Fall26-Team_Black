require "rails_helper"

RSpec.describe Bug do
  describe ".priority_options" do
    it "formats priorities for the bug form" do
      expect(described_class.priority_options).to eq(
        [
          [ "Routine", "routine" ],
          [ "Low", "low" ],
          [ "Medium", "medium" ],
          [ "High", "high" ],
          [ "Urgent", "urgent" ]
        ]
      )
    end
  end

  describe ".status_options" do
    it "formats statuses for the bug form" do
      expect(described_class.status_options).to eq(
        [
          [ "Open", "open" ],
          [ "In progress", "in_progress" ],
          [ "Closed", "closed" ]
        ]
      )
    end
  end
end
