import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "imagesInput",
    "filesInput",
    "imagesPreview",
    "imagesList",
    "imagesPrevious",
    "imagesNext",
    "filesPreview",
    "filesList",
    "filesPrevious",
    "filesNext"
  ]

  connect() {
    this.previewUrls = []
  }

  imagesChanged() {
    this.clearImagePreviews()
    const files = Array.from(this.imagesInputTarget.files)
    this.imagesPreviewTarget.hidden = files.length === 0
    this.imagesPreviousTarget.hidden = files.length <= 1
    this.imagesNextTarget.hidden = files.length <= 1
    this.imagesListTarget.replaceChildren()

    files.forEach((file) => {
      const item = document.createElement("div")
      item.className = "attachment-image-item"

      const image = document.createElement("img")
      image.src = URL.createObjectURL(file)
      image.alt = file.name
      this.previewUrls.push(image.src)
      item.append(image)
      this.imagesListTarget.append(item)
    })
  }

  filesChanged() {
    const files = Array.from(this.filesInputTarget.files)
    this.filesPreviewTarget.hidden = files.length === 0
    this.filesPreviousTarget.hidden = files.length <= 1
    this.filesNextTarget.hidden = files.length <= 1
    this.filesListTarget.replaceChildren()

    files.forEach((file) => {
      const item = document.createElement("div")
      item.className = "attachment-file-item"

      const icon = document.createElement("span")
      icon.className = "attachment-file-icon"
      icon.setAttribute("aria-hidden", "true")
      icon.textContent = "▤"

      const filename = document.createElement("span")
      filename.textContent = file.name
      item.append(icon, filename)
      this.filesListTarget.append(item)
    })
  }

  disconnect() {
    this.clearImagePreviews()
  }

  clearImagePreviews() {
    this.previewUrls.forEach((url) => URL.revokeObjectURL(url))
    this.previewUrls = []
  }
}
