class BugsController < ApplicationController
  before_action :authenticate_user!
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
    raise ActiveRecord::RecordNotFound unless @bug.editable_by?(current_user)
  end
  def update
    attributes = bug_params
    status_requested = attributes.key?(:status) && attributes[:status] != @bug.status
    field_attributes = attributes.slice(:title, :description, :replication, :priority)
    field_requested = field_attributes.keys.any?

    unless @bug.editable_by?(current_user)
      field_attributes.each_key { |field| attributes.delete(field) }
      alert = "You don't have permission to edit this bug." if field_requested
    end

    if status_requested && @bug.closed?
      attributes.delete(:status)
      alert = "A closed bug's status can't be changed."
    elsif status_requested && !@bug.status_change_allowed_by?(current_user)
      attributes.delete(:status)
      alert = "You don't have permission to change this bug's status."
    end

    if @bug.update(attributes)
      notice =
        if @bug.saved_change_to_status?
          "Status changed."
        elsif @bug.saved_change_to_priority?
          "Priority changed."
        elsif alert
          nil
        else
          "Bug updated."
        end

      redirect_to project_bug_path(@project, @bug), notice:, alert:
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_project
    @project = current_user.projects.find_by(id: params[:project_id]) ||
               current_user.owned_projects.find(params[:project_id])
  end

  def set_bug
    @bug = @project.bugs.find(params[:id])
  end

  def bug_params
    params.expect(bug: [ :title, :description, :replication, :priority, :status ])
  end
end
