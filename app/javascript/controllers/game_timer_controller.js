import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["timeRemaining", "progressBar"]
  static values = {
    duration: { type: Number, default: 120 },
    remaining: { type: Number, default: 120 },
    gameId: String
  }

  connect() {
    this.countdown = this.remainingValue || this.durationValue
    this.updateDisplay()
    this.startTimer()
  }

  startTimer() {
    this.timer = setInterval(() => {
      this.countdown--
      this.updateDisplay()

      if (this.countdown <= 0) {
        clearInterval(this.timer)
        Turbo.visit(`/games/${this.gameIdValue}/game_stats`)
      }
    }, 1000)
  }

  updateDisplay() {
    this.timeRemainingTarget.textContent = this.countdown
    const percentage = (this.countdown / this.durationValue) * 100
    this.progressBarTarget.style.width = `${percentage}%`
  }

  disconnect() {
    if (this.timer) {
      clearInterval(this.timer)
    }
  }
}