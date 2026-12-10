import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["track"]

  previous() {
    this.scroll(-1)
  }

  next() {
    this.scroll(1)
  }

  scroll(direction) {
    this.trackTarget.scrollBy({
      left: direction * this.trackTarget.clientWidth,
      behavior: "smooth"
    })
  }
}
