import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.tomSelect = new window.TomSelect(this.element, {
      plugins: ["remove_button"],
      maxOptions: 500,
      placeholder: "Search students…",
    })
  }

  disconnect() {
    if (this.tomSelect) {
      this.tomSelect.destroy()
    }
  }
}
