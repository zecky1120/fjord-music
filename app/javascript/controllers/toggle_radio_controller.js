import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="toggle-radio"
export default class extends Controller {
  static targets = ['trigger', 'content', 'input']

  connect() {
    this.toggle()
  }

  toggle() {
    const isTarget = this.triggerTarget.checked

    this.contentTarget.classList.toggle('hidden', !isTarget)

    this.inputTargets.forEach(input => {
      input.disabled = !isTarget
      if(!isTarget) {
        input.value = ''
      }
    });
  }
}
