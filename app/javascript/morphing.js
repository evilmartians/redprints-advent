import { Runtime } from "reactionview"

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

// The Herb runtime does not follow a morph (a click on a `data-herb-*` button after a morph hangs the page):
// stop it before the morph and start it again on the new DOM
document.addEventListener("turbo:before-render", (event) => {
  if (event.detail.renderMethod === "morph") Runtime.get()?.stop()
})

document.addEventListener("turbo:morph", () => {
  Runtime.start({state: {debounce: 150}})
})
