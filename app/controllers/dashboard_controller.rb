class DashboardController < ApplicationController
  before_action :authenticate_user!

  def index
    # blank page
    @projects = (current_user.projects + current_user.owned_projects).uniq
  end
  # [LHouchin] the following was causing an error.  I don't know if
  # this is something in work but it was creating errors
  # endng webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
end
