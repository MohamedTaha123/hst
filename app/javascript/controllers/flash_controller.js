import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    setTimeout(() => {
      this.dismiss()
    }, 5000)
  }

  dismiss() {
    this.element.classList.add('translate-x-full')
    setTimeout(() => {
      this.element.remove()
    }, 300)
  }
}