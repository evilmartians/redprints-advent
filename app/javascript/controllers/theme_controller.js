import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  toggle() {
    const theme = document.documentElement.dataset.theme === "dark" ? "light" : "dark"

    document.documentElement.dataset.theme = theme

    try {
      localStorage.setItem("theme", theme)
    } catch {
      // Storage can be unavailable (private mode); the theme then lasts until the next page load
    }
  }
}
