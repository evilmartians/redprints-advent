// Add scoped styles from a frame requests (once per style definition)
const adoptStyles = (styles) => {
  const present = new Set([...document.head.querySelectorAll("style[data-herb-scoped-styles]")].map((style) => style.textContent))

  for (const style of styles) {
    if (!present.has(style.textContent)) document.head.append(style)
  }
}

// Keep track of in-flight responses: we only have raw response access on fetch events, not frame events
const inflightResponses = new WeakMap()

document.addEventListener("turbo:before-fetch-response", (event) => {
  if (event.target.localName !== "turbo-frame") return

  inflightResponses.set(event.target, event.detail.fetchResponse)
})

document.addEventListener("turbo:before-frame-render", (event) => {
  const response = inflightResponses.get(event.target)
  if (!response) return

  inflightResponses.delete(event.target)

  const render = event.detail.render

  // Ensure styles are applide before we render the frame
  event.detail.render = (prevEl, newEl) => {
    response.responseHTML.then((html) => {
      if (!html) return
      const styles = new DOMParser().parseFromString(html, "text/html").head.querySelectorAll("style[data-herb-scoped-styles]")

      adoptStyles(styles);
    }).then(() => render(prevEl, newEl))
  }
})
