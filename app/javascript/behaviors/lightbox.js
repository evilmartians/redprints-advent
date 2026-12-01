// <Shared.Lightbox /> (one <dialog> on the page) shows an image of rich text at a larger size. A click on an image
// opens it (rich text is sanitized, so the images have no attributes of their own: the link around each image has the
// larger version); in a gallery, the arrows and the arrow keys go through its images
const states = new WeakMap()

export default {
  connect(dialog) {
    const state = { links: [], index: 0, open: (event) => openFromLink(dialog, event) }
    states.set(dialog, state)

    document.addEventListener("click", state.open)
    dialog.addEventListener("click", handleDialogClick)
    dialog.addEventListener("keydown", handleKeydown)
  },

  disconnect(dialog) {
    document.removeEventListener("click", states.get(dialog)?.open)
    dialog.removeEventListener("click", handleDialogClick)
    dialog.removeEventListener("keydown", handleKeydown)
    states.delete(dialog)
  }
}

function openFromLink(dialog, event) {
  const link = event.target.closest(".lexxy-content figure.attachment a[href]")
  if (!link || event.defaultPrevented || event.metaKey || event.ctrlKey || event.shiftKey) return

  event.preventDefault()

  const gallery = link.closest(".attachment-gallery")
  const links = gallery ? [...gallery.querySelectorAll("figure.attachment a[href]")] : [link]

  Object.assign(states.get(dialog), { links, index: links.indexOf(link) })
  show(dialog)
  dialog.showModal()
}

function show(dialog) {
  const { links, index } = states.get(dialog)
  const link = links[index]
  const image = dialog.querySelector("[data-lightbox-image]")

  image.src = link.href
  image.alt = link.querySelector("img")?.alt ?? ""
  dialog.querySelector("[data-lightbox-caption]").textContent = link.closest("figure")?.querySelector("figcaption")?.textContent ?? ""

  for (const button of dialog.querySelectorAll("[data-lightbox-previous], [data-lightbox-next]")) button.hidden = links.length < 2
}

function step(dialog, by) {
  const state = states.get(dialog)
  state.index = (state.index + by + state.links.length) % state.links.length
  show(dialog)
}

function handleDialogClick(event) {
  const dialog = event.currentTarget

  if (event.target === dialog || event.target.closest("[data-lightbox-close]")) dialog.close()
  else if (event.target.closest("[data-lightbox-previous]")) step(dialog, -1)
  else if (event.target.closest("[data-lightbox-next]")) step(dialog, 1)
}

function handleKeydown(event) {
  const dialog = event.currentTarget
  if (states.get(dialog).links.length < 2) return

  if (event.key === "ArrowLeft") step(dialog, -1)
  if (event.key === "ArrowRight") step(dialog, 1)
}
