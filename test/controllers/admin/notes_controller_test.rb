require "test_helper"

class Admin::NotesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @admin = users(:one)
    @workspace = workspaces(:one)
    @note = notes(:one)
    sign_in_as(@admin)
  end

  test "admin can view notes using the normal workspace interface" do
    get admin_workspace_notes_path(@workspace, user_id: @admin.id)

    assert_response :success
    assert_select "h1", @workspace.name
    assert_select "a.note-title", text: @note.title
    assert_select "summary", text: "Участники"
    assert_select "a", text: /Новая заметка/, count: 0
  end

  test "admin can view a note without an edit action" do
    get admin_workspace_note_path(@workspace, @note, user_id: @admin.id)

    assert_response :success
    assert_select "h1", @note.title
    assert_select "a, button", text: "Редактировать", count: 0
    assert_select "button", text: "Удалить"
  end

  test "admin can delete a note and return to the workspace" do
    assert_difference "Note.count", -1 do
      delete admin_workspace_note_path(@workspace, @note, user_id: @admin.id)
    end

    assert_redirected_to admin_workspace_notes_path(@workspace, user_id: @admin.id)
  end

  test "admin routes do not provide note editing" do
    assert_raises(ActionController::RoutingError) do
      Rails.application.routes.recognize_path(
        "/admin/workspaces/#{@workspace.id}/notes/#{@note.id}",
        method: :patch
      )
    end
  end

  test "regular users cannot view notes through admin routes" do
    sign_out
    sign_in_as(users(:two))

    get admin_workspace_notes_path(@workspace)

    assert_redirected_to root_path
  end
end
