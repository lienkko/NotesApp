module Admin
  class NotesController < ApplicationController
    before_action :require_admin
    before_action :set_workspace
    before_action :set_admin_user
    before_action :set_note, only: %i[show destroy]

    def index
      @notes = @workspace.notes.includes(:category)
      @notes = if params[:category_id] == "none"
        @notes.where(category_id: nil)
      elsif params[:category_id].present?
        @notes.where(category_id: params[:category_id])
      else
        @notes
      end

      @notes = case params[:sort]
      when "oldest"
        @notes.order(created_at: :asc)
      when "title"
        @notes.order(title: :asc)
      else
        @notes.order(created_at: :desc)
      end
    end

    def show
    end

    def destroy
      @note.destroy!
      redirect_to admin_workspace_notes_path(@workspace, user_id: @admin_user.id),
        notice: "Заметка удалена."
    end

    private

    def set_workspace
      @workspace = Workspace.find(params[:workspace_id])
    end

    def set_admin_user
      @admin_user = User.find_by(id: params[:user_id]) || @workspace.user
    end

    def set_note
      @note = @workspace.notes.includes(:category, :tags).find(params[:id])
    end
  end
end
