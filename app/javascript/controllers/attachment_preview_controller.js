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
    this.selectedImages = []
    this.selectedFiles = []
  }

  imagesChanged() {
    this.selectedImages = this.mergeFiles(
      this.selectedImages,
      Array.from(this.imagesInputTarget.files)
    )
    this.setInputFiles(this.imagesInputTarget, this.selectedImages)
    this.renderImages()
  }

  addImage(event) {
    this.selectedImages = this.mergeFiles(this.selectedImages, [event.detail.file])
    this.setInputFiles(this.imagesInputTarget, this.selectedImages)
    this.renderImages()
  }

  renderImages() {
    this.clearImagePreviews()
    const files = this.selectedImages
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
    this.selectedFiles = this.mergeFiles(
      this.selectedFiles,
      Array.from(this.filesInputTarget.files)
    )
    this.setInputFiles(this.filesInputTarget, this.selectedFiles)
    const files = this.selectedFiles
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

  mergeFiles(existingFiles, newFiles) {
    return existingFiles.concat(newFiles)
  }

  setInputFiles(input, files) {
    const transfer = new DataTransfer()
    files.forEach((file) => transfer.items.add(file))
    input.files = transfer.files
  }
}
