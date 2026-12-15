require "test_helper"
require "base64"
require "stringio"

class NotesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:one)
    @workspace = workspaces(:one)
    @category = categories(:one)
    sign_in_as(@user)
  end

  test "creates a note with a category and multiple tags" do
    assert_difference "Note.count", 1 do
      assert_difference "Tag.count", 2 do
        assert_difference "NoteTag.count", 2 do
          post notes_path(workspace_id: @workspace.id), params: {
            note: {
              title: "Новая заметка",
              body: "Текст заметки",
              category_id: @category.id,
              tag_names: "ruby, rails"
            }
          }
        end
      end
    end

    note = Note.order(:id).last
    assert_redirected_to note_path(note)
    assert_equal @workspace, note.workspace
    assert_equal [ "rails", "ruby" ], note.tags.order(:name).pluck(:name)
  end

  test "creates a note with separate image and file attachments" do
    image_contents = Base64.decode64(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
    )
    images = [
      uploaded_file("photo.png", "image/png", image_contents),
      uploaded_file("second-photo.png", "image/png", image_contents)
    ]
    documents = [
      uploaded_file("meeting-notes.txt", "text/plain", "Meeting notes"),
      uploaded_file("appendix.txt", "text/plain", "Appendix")
    ]

    assert_difference "Note.count", 1 do
      post notes_path(workspace_id: @workspace.id), params: {
        note: {
          title: "Заметка с вложениями",
          body: "Основной текст",
          images: images,
          files: documents
        }
      }
    end

    note = Note.order(:id).last
    assert_equal [ "photo.png", "second-photo.png" ],
      note.images.map { |attachment| attachment.filename.to_s }
    assert_equal [ "appendix.txt", "meeting-notes.txt" ],
      note.files.map { |attachment| attachment.filename.to_s }.sort
  ensure
    images&.each { |image| image.tempfile.close }
    documents&.each { |document| document.tempfile.close }
  end

  test "rejects non-image uploads in the image field" do
    upload = uploaded_file("not-an-image.txt", "text/plain", "plain text")

    assert_no_difference "Note.count" do
      post notes_path(workspace_id: @workspace.id), params: {
        note: {
          title: "Заметка",
          body: "Основной текст",
          images: [ upload ]
        }
      }
    end

    assert_response :unprocessable_entity
    assert_select ".notes-message-error", /изображениями/
  ensure
    upload&.tempfile&.close
  end

  test "shows photos and downloadable files below the note body" do
    note = notes(:one)
    image_contents = Base64.decode64(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
    )
    images = [
      uploaded_file("photo.png", "image/png", image_contents),
      uploaded_file("second-photo.png", "image/png", image_contents)
    ]
    documents = [
      uploaded_file("report.pdf", "application/pdf", "PDF contents"),
      uploaded_file("appendix.txt", "text/plain", "Appendix")
    ]
    note.images.attach(images)
    note.files.attach(documents)

    get note_path(note)

    assert_response :success
    assert_select ".attachment-image-item", count: 2
    assert_select ".image-viewer-navigation", count: 2
    assert_select ".attachment-file-item", count: 2
    assert_select ".attachment-file-item[download='report.pdf']"
    assert_select ".image-viewer-dialog[aria-label='Просмотр фотографий']"

    get rails_blob_path(note.files.first, disposition: "attachment")
    assert_response :redirect
    follow_redirect!
    assert_response :success
    assert_includes response.headers["Content-Disposition"], "attachment"
  ensure
    images&.each { |image| image.tempfile.close }
    documents&.each { |document| document.tempfile.close }
  end

  test "edit form has separate image and file upload controls" do
    get edit_note_path(notes(:one))

    assert_response :success
    assert_select "form[enctype='multipart/form-data']"
    assert_select "input[type='file'][name='note[images][]'][multiple]"
    assert_select "input[type='file'][name='note[files][]'][multiple]"
    assert_select "label[for='note-images']", text: "Добавить изображения"
    assert_select "label[for='note-files']", text: "Добавить файлы"
    assert_select "[data-controller='attachment-preview']"
    assert_select "[data-controller='handwriting']"
    assert_select "canvas[aria-label='Область для рукописного ввода']"
    assert_select "canvas[data-action*='mousedown->handwriting#start']"
    assert_select "canvas[data-action*='mousemove->handwriting#draw']"
    assert_select "canvas[data-action*='mouseup@window->handwriting#stop']"
    assert_select "button[data-action='handwriting#save']", text: "Добавить рисунок к изображениям"
    assert_select "[data-action='handwriting:created->attachment-preview#addImage']"
    assert_select "[data-attachment-preview-target='imagesPreview'][hidden]"
    assert_select "[data-attachment-preview-target='filesPreview'][hidden]"
    assert_select ".attachment-save-hint", /после нажатия «Сохранить заметку»/
  end

  test "keeps existing attachments when editing a note" do
    note = notes(:one)
    image = uploaded_file(
      "photo.png",
      "image/png",
      Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC")
    )
    document = uploaded_file("report.pdf", "application/pdf", "PDF contents")
    note.images.attach(image)
    note.files.attach(document)
    image_id = note.images.first.signed_id
    file_id = note.files.first.signed_id

    patch note_path(note), params: {
      note: {
        title: "Обновлённый заголовок",
        body: "Обновлённый текст",
        images: [ image_id ],
        files: [ file_id ]
      }
    }

    assert_redirected_to note_path(note)
    assert_equal [ "photo.png" ], note.reload.images.map { |attachment| attachment.filename.to_s }
    assert_equal [ "report.pdf" ], note.files.map { |attachment| attachment.filename.to_s }
  ensure
    image&.tempfile&.close
    document&.tempfile&.close
  end

  test "marks persisted images and files for removal while editing" do
    note = notes(:one)
    image_contents = Base64.decode64(
      "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC"
    )
    images = [
      uploaded_file("remove.png", "image/png", image_contents),
      uploaded_file("keep.png", "image/png", image_contents)
    ]
    documents = [
      uploaded_file("remove.txt", "text/plain", "Remove"),
      uploaded_file("keep.txt", "text/plain", "Keep")
    ]
    note.images.attach(images)
    note.files.attach(documents)
    image_to_remove, image_to_keep = note.images.to_a
    file_to_remove, file_to_keep = note.files.to_a

    patch note_path(note), params: {
      note: {
        title: note.title,
        body: note.body,
        images: [ image_to_remove.signed_id, image_to_keep.signed_id ],
        files: [ file_to_remove.signed_id, file_to_keep.signed_id ],
        remove_image_ids: [ image_to_remove.id ],
        remove_file_ids: [ file_to_remove.id ]
      }
    }

    assert_redirected_to note_path(note)
    assert_equal [ "keep.png" ], note.reload.images.map { |attachment| attachment.filename.to_s }
    assert_equal [ "keep.txt" ], note.files.map { |attachment| attachment.filename.to_s }
  ensure
    images&.each { |image| image.tempfile.close }
    documents&.each { |document| document.tempfile.close }
  end

  test "edit form renders removable controls for existing attachments" do
    note = notes(:one)
    image = uploaded_file(
      "photo.png",
      "image/png",
      Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADUlEQVR4nGP4z8AAAAMBAQDJ/pLvAAAAAElFTkSuQmCC")
    )
    document = uploaded_file("report.pdf", "application/pdf", "PDF contents")
    note.images.attach(image)
    note.files.attach(document)

    get edit_note_path(note)

    assert_response :success
    assert_select ".attachment-removable[aria-label='Удалить фотографию photo.png?']"
    assert_select ".attachment-removable[aria-label='Удалить файл report.pdf?']"
    assert_select "input[name='note[remove_image_ids][]'][disabled]"
    assert_select "input[name='note[remove_file_ids][]'][disabled]"
    assert_select ".attachment-save-hint", /Повторный клик отменит отметку/
  ensure
    image&.tempfile&.close
    document&.tempfile&.close
  end

  test "does not create an invalid note" do
    assert_no_difference "Note.count" do
      post notes_path(workspace_id: @workspace.id), params: {
        note: { title: "", body: "", category_id: "", tag_names: "" }
      }
    end

    assert_response :unprocessable_entity
    assert_select ".note-form"
  end

  test "updates a note and replaces its tags" do
    note = notes(:one)

    patch note_path(note), params: {
      note: {
        title: "Обновлённая заметка",
        body: "Обновлённый текст",
        category_id: "",
        tag_names: "updated, important"
      }
    }

    assert_redirected_to note_path(note)
    note.reload
    assert_equal "Обновлённая заметка", note.title
    assert_equal [ "important", "updated" ], note.tags.order(:name).pluck(:name)
    assert_nil note.category
  end

  test "filters notes by category" do
    get notes_path(workspace_id: @workspace.id, category_id: @category.id)

    assert_response :success
    assert_select ".note-title", count: 1, text: notes(:one).title
  end

  test "cannot open another user's workspace" do
    get workspace_path(workspaces(:two))

    assert_redirected_to workspaces_path
  end

  test "guest can read notes in a public workspace without management controls" do
    @workspace.update!(is_public: true)
    sign_out

    get workspace_path(@workspace)

    assert_redirected_to notes_path(workspace_id: @workspace.id)

    get notes_path(workspace_id: @workspace.id)

    assert_response :success
    assert_select ".note-card", count: 2
    assert_select ".note-title", text: notes(:one).title
    assert_select "a", text: "+ Новая заметка", count: 0
    assert_select ".workspace-members-menu", count: 0
  end

  test "guest can view a public note without edit or delete controls" do
    note = notes(:one)
    @workspace.update!(is_public: true)
    sign_out

    get note_path(note)

    assert_response :success
    assert_select "h1", text: note.title
    assert_select "a", text: "Редактировать", count: 0
    assert_select ".danger-button", count: 0
    assert_select ".visibility-badge", text: "Только просмотр"
  end

  test "non-member cannot edit a note in a public workspace" do
    note = notes(:one)
    original_body = note.body
    @workspace.update!(is_public: true)
    sign_out
    sign_in_as(users(:two))

    patch note_path(note), params: { note: { title: note.title, body: "Изменённый текст" } }

    assert_response :not_found
    assert_equal original_body, note.reload.body

    assert_no_difference "Note.count" do
      delete note_path(note)
    end

    assert_response :not_found
    assert_equal original_body, note.reload.body
  end

  test "public workspace members have read-only access while it is public" do
    note = notes(:one)
    original_body = note.body
    member = users(:two)
    @workspace.workspace_memberships.create!(user: member)
    @workspace.update!(is_public: true)
    sign_out
    sign_in_as(member)

    get notes_path(workspace_id: @workspace.id)

    assert_response :success
    assert_select "a", text: "+ Новая заметка", count: 0
    assert_select ".workspace-members-menu", count: 0

    patch note_path(note), params: { note: { title: note.title, body: "Изменённый текст" } }

    assert_response :not_found
    assert_equal original_body, note.reload.body
  end

  test "workspace members keep note editing access while workspace is private" do
    note = notes(:one)
    member = users(:two)
    @workspace.workspace_memberships.create!(user: member)
    sign_out
    sign_in_as(member)

    patch note_path(note), params: { note: { title: note.title, body: "Изменённый текст" } }

    assert_redirected_to note_path(note)
    assert_equal "Изменённый текст", note.reload.body
  end

  test "guest cannot read a private workspace" do
    sign_out

    get notes_path(workspace_id: @workspace.id)

    assert_redirected_to root_path
  end

  test "destroys a note and returns to its workspace" do
    note = notes(:one)

    assert_difference "Note.count", -1 do
      delete note_path(note)
    end

    assert_redirected_to notes_path(workspace_id: @workspace.id)
  end

  private

  def uploaded_file(filename, content_type, contents)
    Rack::Test::UploadedFile.new(
      StringIO.new(contents),
      content_type,
      true,
      original_filename: filename
    )
  end
end
