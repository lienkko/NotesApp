require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get root_url

    assert_response :success
    assert_select "header.notes-header"
    assert_select "main.notes-app"
    assert_select "h1", text: "Рабочие области"
    assert_select "a", text: "Войти"
    assert_select "a", text: "Зарегистрироваться"
  end

  test "shows only public workspaces on the home page" do
    workspaces(:two).update!(is_public: true)

    get root_url

    assert_response :success
    assert_select ".public-workspace-card", count: 1
    assert_select ".note-title", text: workspaces(:two).name
    assert_select ".note-title", text: workspaces(:one).name, count: 0
    assert_select "a[href='#{workspace_path(workspaces(:two))}']", text: "Просмотреть заметки →"
  end

  test "authenticated users see the public feed and their workspace link" do
    sign_in_as(users(:one))
    workspaces(:two).update!(is_public: true)

    get root_url

    assert_response :success
    assert_select ".public-workspace-card", count: 1
    assert_select "a[href='#{workspaces_path}']", text: "Мои рабочие области"
  end
end
