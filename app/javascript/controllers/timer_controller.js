import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["countdown", "form"]
  static values = {
    duration: Number,
    remaining: { type: Number, default: 20 }
  }

  connect() {
    this.countdown = this.remainingValue || this.durationValue
    this.updateDisplay()
    this.startTimer()
  }

  disconnect() {
    if (this.timer) {
      clearInterval(this.timer)
    }
  }

  startTimer() {
    this.timer = setInterval(() => {
      this.countdown--
      this.updateDisplay()

      if (this.countdown <= 0) {
        clearInterval(this.timer)
        this.formTarget.querySelector('input[name="remaining_time"]').value = 0
        this.formTarget.requestSubmit()
      }
    }, 1000)
  }

  updateDisplay() {
    this.countdownTarget.textContent = this.countdown
  }
}