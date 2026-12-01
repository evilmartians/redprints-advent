import { Runtime } from "reactionview"
import { defineBehaviors } from "behaviors"

// Page refreshes morph the page (`turbo_refreshes_with method: :morph`). Keep the client state that the server does not know,
// as in https://evilmartians.com/chronicles/hotwire-rails-summit-interactive-multi-step-forms-peak-ux

// An element keeps the attributes that it lists in `data-turbo-morph-permanent-attrs` (for example, an open thread)
document.addEventListener("turbo:before-morph-attribute", (event) => {
  const permanent = event.target.getAttribute("data-turbo-morph-permanent-attrs")?.split(/\s+/) ?? []

  if (permanent.includes(event.detail.attributeName)) event.preventDefault()
})

// A Lexxy editor is not morphed: the new editor replaces the old one
document.addEventListener("turbo:before-morph-element", (event) => {
  const { newElement } = event.detail

  if (event.target.localName !== "lexxy-editor" || !newElement) return

  event.preventDefault()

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

// The Herb runtime does not follow a morph (a click on a `data-herb-*` button after a morph hangs the page):
// stop it before the morph and start it again on the new DOM
document.addEventListener("turbo:before-render", (event) => {
  if (event.detail.renderMethod === "morph") Runtime.get()?.stop()
})

document.addEventListener("turbo:morph", () => {
  defineBehaviors(Runtime.start({state: {debounce: 150}}))
})
