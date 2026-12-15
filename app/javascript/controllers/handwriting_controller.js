import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["canvas", "saveButton", "status"]

  connect() {
    this.drawingContext = this.canvasTarget.getContext("2d")
    this.drawing = false
    this.hasDrawing = false
    this.saving = false
    this.clearCanvas()
  }

  start(event) {
    if (event.button !== 0) return

    event.preventDefault()
    this.drawing = true
    const point = this.pointFromEvent(event)
    this.drawingContext.beginPath()
    this.drawingContext.moveTo(point.x, point.y)
    this.drawingContext.lineTo(point.x + 0.1, point.y + 0.1)
    this.drawingContext.stroke()
    this.hasDrawing = true
  }

  draw(event) {
    if (!this.drawing) return

    event.preventDefault()
    const point = this.pointFromEvent(event)
    this.drawingContext.lineTo(point.x, point.y)
    this.drawingContext.stroke()
  }

  stop() {
    if (!this.drawing) return

    this.drawing = false
    this.drawingContext.closePath()
  }

  clear() {
    this.clearCanvas()
    this.statusTarget.textContent = ""
  }

  save() {
    if (!this.hasDrawing) {
      this.statusTarget.textContent = "Сначала нарисуйте что-нибудь."
      return
    }

    if (this.saving) return

    this.saving = true
    this.saveButtonTarget.disabled = true
    this.statusTarget.textContent = "Подготовка изображения..."

    this.canvasTarget.toBlob((blob) => {
      this.saving = false
      this.saveButtonTarget.disabled = false

      if (!blob) {
        this.statusTarget.textContent = "Не удалось создать изображение. Попробуйте ещё раз."
        return
      }

      const file = new File([blob], `handwritten-note-${Date.now()}.png`, {
        type: "image/png"
      })
      this.element.dispatchEvent(new CustomEvent("handwriting:created", {
        bubbles: true,
        detail: { file }
      }))
      this.clearCanvas()
      this.statusTarget.textContent = "Рисунок добавлен к выбранным изображениям."
    }, "image/png")
  }

  pointFromEvent(event) {
    const bounds = this.canvasTarget.getBoundingClientRect()
    return {
      x: (event.clientX - bounds.left) * (this.canvasTarget.width / bounds.width),
      y: (event.clientY - bounds.top) * (this.canvasTarget.height / bounds.height)
    }
  }

  clearCanvas() {
    this.drawingContext.fillStyle = "#fff"
    this.drawingContext.fillRect(0, 0, this.canvasTarget.width, this.canvasTarget.height)
    this.drawingContext.strokeStyle = "#172033"
    this.drawingContext.lineWidth = 5
    this.drawingContext.lineCap = "round"
    this.drawingContext.lineJoin = "round"
    this.hasDrawing = false
  }
}
