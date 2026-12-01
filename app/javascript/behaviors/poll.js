import * as Turbo from "@hotwired/turbo"

// <Shared.Poll interval="30" jitter="30" /> refreshes the page (a morph) after `interval` + a random part of `jitter` seconds.
// A hidden tab refreshes when it becomes visible again
const timers = new WeakMap()

export default {
  connect(element) {
    const seconds = Number(element.dataset.poll) + Math.random() * Number(element.dataset.pollJitter || 0)
    timers.set(element, setTimeout(refreshWhenVisible, seconds * 1000))
  },

  disconnect(element) {
    clearTimeout(timers.get(element))
    timers.delete(element)
  }
}

function refreshWhenVisible() {
  if (document.visibilityState === "visible") return Turbo.session.refresh(window.location.href)

  document.addEventListener("visibilitychange", refreshWhenVisible, { once: true })
}
