import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["toggleButton", "icon"]
  static values = { playing: Boolean }

  togglePlay() {
    this.playingValue = !this.playingValue
    this.updateIcon()
    
    const iframe = document.getElementById("spotify-player")
    if (iframe) {
      iframe.contentWindow.postMessage({
        command: this.playingValue ? 'play' : 'pause'
      }, "*")
    }
  }

  updateIcon() {
    this.iconTarget.textContent = this.playingValue ? "❚❚" : "▶"
  }
}