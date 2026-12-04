class BugsController < ApplicationController
  before_action :set_project
  before_action :set_bug, only: %i[show edit update]

  def index
    @bugs = @project.bugs.order(created_at: :desc)
  end
  def show
    @bug = @project.bugs.find(params[:id])
    @comments = @bug.comments.includes(:user).order(created_at: :asc)
  end
  def new
    @bug = @project.bugs.build
  end
  def create
    @bug = @project.bugs.build(bug_params)
    @bug.user = current_user
    if @bug.save
      redirect_to project_bug_path(@project, @bug), notice: "Bug created."
    else
        render :new, status: :unprocessable_entity
    end
  end
  def edit
  end
  def update
    if @bug.update(bug_params)
      notice =
        if @bug.saved_change_to_status?
          "Status changed."
        elsif @bug.saved_change_to_priority?
          "Priority changed."
        else
          "Bug updated."
        end

      redirect_to project_bug_path(@project, @bug), notice:
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_project
    @project = Project.find(params[:project_id])
  end

  def set_bug
    @bug = @project.bugs.find(params[:id])
  end

  def bug_params
    params.expect(bug: [ :title, :description, :replication, :priority, :status ])
  end
end
