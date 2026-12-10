import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggle(event) {
    const item = event.currentTarget
    const removalField = item.nextElementSibling
    const marked = removalField.disabled

    removalField.disabled = !marked
    item.classList.toggle("marked-for-removal", marked)
    item.setAttribute("aria-pressed", String(marked))
    item.setAttribute("aria-label", marked ? item.dataset.undoLabel : item.dataset.removeLabel)
  }
}
