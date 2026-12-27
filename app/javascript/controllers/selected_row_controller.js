import { Controller } from "@hotwired/stimulus"

// Marks the table row whose log is open in the side panel.
export default class extends Controller {
  select({ currentTarget }) {
    this.element.querySelector("tr[aria-current]")?.removeAttribute("aria-current")
    currentTarget.closest("tr").setAttribute("aria-current", "true")
  }
}
