require "rails_helper"

RSpec.describe "Comments", type: :request do
  describe "POST /bugs/:bug_id/comments" do
    let(:bug) { create(:bug) }
    let(:user) { create(:membership, project: bug.project).user }

    before { sign_in user }

    it "creates a comment for the bug and attributes it to the current user" do
      expect {
        post bug_comments_path(bug), params: { comment: { comment: "I can reproduce this" } }
      }.to change(Comment, :count).by(1)

      comment = Comment.last
      expect(comment.bug).to eq(bug)
      expect(comment.user).to eq(user)
      expect(response).to redirect_to(project_bug_path(bug.project, bug))
    end

    it "does not create a blank comment" do
      expect {
        post bug_comments_path(bug), params: { comment: { comment: "" } }
      }.not_to change(Comment, :count)

      expect(response).to redirect_to(project_bug_path(bug.project, bug))
    end

    it "does not create a whitespace-only comment" do
      expect {
        post bug_comments_path(bug), params: { comment: { comment: "   " } }
      }.not_to change(Comment, :count)

      expect(response).to redirect_to(project_bug_path(bug.project, bug))
    end

    it "does not let a non-member comment" do
      sign_in create(:user)

      expect {
        post bug_comments_path(bug), params: { comment: { comment: "Sneaky" } }
      }.not_to change(Comment, :count)

      expect(response).to have_http_status(:not_found)
    end

    it "redirects a signed-out user to sign in" do
      sign_out user

      expect {
        post bug_comments_path(bug), params: { comment: { comment: "Anonymous" } }
      }.not_to change(Comment, :count)

      expect(response).to have_http_status(:redirect)
    end
  end
end
