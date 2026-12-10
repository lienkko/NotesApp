module Admin
  class WorkspacesController < ApplicationController
    before_action :require_admin
    before_action :set_user, only: :index
    before_action :set_workspace, only: :destroy

    def index
      @workspaces = @user.accessible_workspaces
        .includes(:user, :members, :notes)
        .order(:name)
    end

    def destroy
      user_id = @workspace.user_id
      @workspace.destroy!
      redirect_to admin_user_workspaces_path(user_id), notice: "Рабочая область удалена."
    end

    private

    def set_user
      @user = User.find(params[:user_id])
    end

    def set_workspace
      @workspace = Workspace.find(params[:id])
    end
  end
end
