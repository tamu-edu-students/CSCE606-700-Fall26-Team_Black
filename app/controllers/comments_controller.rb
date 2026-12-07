class CommentsController < ApplicationController
  before_action :authenticate_user!

  def create
    @bug = Bug.find(params[:bug_id])
    raise ActiveRecord::RecordNotFound.new("bug not found") unless member_of?(@bug.project)

    @comment = @bug.comments.build(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to [ @bug.project, @bug ], notice: "Comment added."
    else
      redirect_to [ @bug.project, @bug ], alert: "Could not save comment."
    end
  end

  private

  def member_of?(project)
    project.owner_id == current_user.id || project.memberships.exists?(user: current_user)
  end

  def comment_params
    params.require(:comment).permit(:comment)
  end
end
