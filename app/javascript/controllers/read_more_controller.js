import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="read-more"
export default class extends Controller {
  static targets = ['button', 'content', 'buttonWrapper']

  connect() {
    this.checkOverflow();
  }

  checkOverflow() {
    const content = this.contentTarget

    if (content.scrollHeight > content.clientHeight) {
      this.buttonWrapperTarget.classList.remove('hidden')
      this.buttonWrapperTarget.classList.add('flex')
    }
  }

  toggle() {
    const isClamped = this.contentTarget.classList.toggle('line-clamp-1')

    this.buttonTarget.textContent = isClamped ? '続きを読む' : '一部を表示'
  }
}
