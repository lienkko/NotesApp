class HomeController < ApplicationController
  allow_unauthenticated_access only: %i[ index ]

  def index
    @public_workspaces = Workspace.publicly_visible.includes(:user).order(created_at: :desc)
  end
end
