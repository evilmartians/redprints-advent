import { StreamActions } from "@hotwired/turbo"

// Page refreshes morph the page (`turbo_refreshes_with method: :morph`). Keep the client state that the server does not know,
// as in https://evilmartians.com/chronicles/hotwire-rails-summit-interactive-multi-step-forms-peak-ux

// An element keeps the attributes that it lists in `data-turbo-morph-permanent-attrs` (for example, an open thread)
document.addEventListener("turbo:before-morph-attribute", (event) => {
  const permanent = event.target.getAttribute("data-turbo-morph-permanent-attrs")?.split(/\s+/) ?? []

  if (permanent.includes(event.detail.attributeName)) event.preventDefault()
})

// A Lexxy editor is not morphed. An active editor (focused, or with changes that its form did not submit yet) stays
// as it is: a refresh that someone else caused keeps the draft. Any other editor is replaced by the new one
document.addEventListener("lexxy:change", (event) => event.target.closest("lexxy-editor")?.setAttribute("data-unsaved", ""))

document.addEventListener("turbo:submit-end", (event) => {
  if (!event.detail.success) return

  for (const editor of event.target.querySelectorAll("lexxy-editor[data-unsaved]")) editor.removeAttribute("data-unsaved")
})

document.addEventListener("turbo:before-morph-element", (event) => {
  const { newElement } = event.detail

  if (event.target.localName !== "lexxy-editor" || !newElement) return

  event.preventDefault()

  if (event.target.hasAttribute("data-unsaved") || event.target.matches(":focus-within")) return

  // The new editor is shorter until it initializes: keep the old height, or the page jumps (Safari has no scroll anchoring)
  newElement.style.minHeight = `${event.target.offsetHeight}px`
  newElement.addEventListener("lexxy:initialize", () => newElement.style.removeProperty("min-height"), { once: true })

  event.target.replaceWith(newElement)
})

// A page refresh (a visit to the current URL) runs without a view transition: Turbo would draw the page as snapshots
// for a moment, and a snapshot loses live effects (the header blur blinks). The new page brings the meta tag back
document.addEventListener("turbo:visit", (event) => {
  if (event.detail.url === window.location.href) document.querySelector('meta[name="view-transition"]')?.remove()
})

// <turbo-stream action="refresh_frame" target="..."> reloads a frame (a morph with `refresh="morph"`), like a page
// refresh but for one frame. Signals that come close together reload the frame once
const frameRefreshes = new WeakMap()

StreamActions.refresh_frame = function () {
  for (const frame of this.targetElements) {
    clearTimeout(frameRefreshes.get(frame))
    frameRefreshes.set(frame, setTimeout(() => frame.reload(), 150))
  }
}
