import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "image", "counter", "thumbnail"]

  connect() {
    this.handleKeydown = this.handleKeydown.bind(this)
  }

  open(event) {
    this.index = this.thumbnailTargets.indexOf(event.currentTarget)
    if (this.index < 0) return

    this.renderImage()
    this.dialogTarget.showModal()
    document.addEventListener("keydown", this.handleKeydown)
  }

  close() {
    this.dialogTarget.close()
  }

  closeOnBackdrop(event) {
    if (event.target === this.dialogTarget) this.close()
  }

  cleanup() {
    document.removeEventListener("keydown", this.handleKeydown)
  }

  previous() {
    this.move(-1)
  }

  next() {
    this.move(1)
  }

  disconnect() {
    this.cleanup()
  }

  move(direction) {
    this.index = (this.index + direction + this.thumbnailTargets.length) % this.thumbnailTargets.length
    this.renderImage()
  }

  renderImage() {
    const thumbnail = this.thumbnailTargets[this.index]
    this.imageTarget.src = thumbnail.dataset.imageViewerSrcParam
    this.imageTarget.alt = thumbnail.dataset.imageViewerFilenameParam
    this.counterTarget.textContent = `${this.index + 1} / ${this.thumbnailTargets.length}`
  }

  handleKeydown(event) {
    if (event.key === "ArrowLeft") this.previous()
    if (event.key === "ArrowRight") this.next()
  }
}
