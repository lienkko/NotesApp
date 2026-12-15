class WorkspacesController < ApplicationController
  allow_unauthenticated_access only: :show
  before_action :resume_session, only: :show
  before_action :set_workspace, only: :show

  def index
    @workspaces = Current.user.accessible_workspaces.order(:name)
  end

  def new
    @workspace = Current.user.workspaces.new
  end

  def create
    @workspace = Current.user.workspaces.new(workspace_params)

    if @workspace.save
      @workspace.workspace_memberships.create!(user: Current.user)
      redirect_to notes_path(workspace_id: @workspace.id)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def toggle_visibility
    @workspace = Current.user.workspaces.find(params[:id])
    @workspace.update!(is_public: !@workspace.is_public)

    visibility = @workspace.is_public? ? "публичной" : "приватной"
    redirect_to workspaces_path, notice: "Рабочая область теперь #{visibility}."
  end

  def show
    return redirect_to(authenticated? ? workspaces_path : root_path) unless @workspace

    redirect_to notes_path(workspace_id: @workspace.id)
  end

private
  def set_workspace
    @workspace = readable_workspaces.find_by(id: params[:id])
  end

  def readable_workspaces
    public_workspaces = Workspace.publicly_visible
    return public_workspaces unless Current.user

    Current.user.accessible_workspaces.or(public_workspaces)
  end

  def workspace_params
    params.expect(workspace: [ :name ])
  end
end
