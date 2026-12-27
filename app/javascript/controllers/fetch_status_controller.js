import { Controller } from "@hotwired/stimulus"

// Asks the server every 2 s whether the mailbox download is over, then reloads the log list.
// Polling, not Action Cable: Apache + Passenger does not serve WebSockets.
export default class extends Controller {
  static targets = ["message", "spinner"]
  static values = { url: String, unknown: String }

  connect() {
    this.attempts = 0
    this.schedule()
  }

  disconnect() {
    clearTimeout(this.timer)
  }

  schedule() {
    this.timer = setTimeout(() => this.check(), 2000)
  }

  async check() {
    const { status, message } = await this.ask()
    if (!this.element.isConnected) return
    if (status === "running" && ++this.attempts < 60) return this.schedule()

    this.spinnerTarget.remove()
    this.messageTarget.textContent = message || this.unknownValue
    this.element.classList.add(status === "done" ? "alert-success" : "alert-error")
    if (status === "done") this.showNewLogs()
  }

  async ask() {
    try {
      const response = await fetch(this.urlValue, { headers: { Accept: "application/json" } })
      return response.ok ? await response.json() : {}
    } catch {
      return {}
    }
  }

  // Only the list: the search in the address bar and the open side panel stay as they are.
  showNewLogs() {
    const list = document.getElementById("log_mails_table")
    if (list.src === location.href) list.reload()
    else list.src = location.href
    this.element.dataset.controller += " auto-dismiss"
  }
}
