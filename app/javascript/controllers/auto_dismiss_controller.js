import { Controller } from "@hotwired/stimulus"

// Fades out and removes the element after 1.5 s.
export default class extends Controller {
  connect() {
    this.timeout = setTimeout(() => {
      this.element.classList.add("opacity-0")
      this.element.addEventListener("transitionend", () => this.element.remove(), { once: true })
    }, 1500)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
