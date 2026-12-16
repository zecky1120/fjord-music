import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="dropdown"
export default class extends Controller {
  static targets = ['menu', 'dropdown']

  connect() {
  }

  toggle() {
    const classList = this.menuTarget.classList

    if (classList.contains('hidden')) {
      classList.replace('hidden', 'block')
    } else {
      classList.replace('block', 'hidden')
    }
  }

  hide(event) {
    if (!this.element.contains(event.target)) {
      this.menuTarget.classList.replace("block", "hidden")
    }
  }
}
