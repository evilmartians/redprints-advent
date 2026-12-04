// Cmd+Enter (Ctrl+Enter) in a rich text editor submits its form. The capture phase runs before Lexxy handles Enter
document.addEventListener("keydown", (event) => {
  if (event.key !== "Enter" || !(event.metaKey || event.ctrlKey)) return

  const form = event.target.closest?.("lexxy-editor")?.closest("form")
  if (!form) return

  event.preventDefault()
  form.requestSubmit()
}, { capture: true })

// Lexxy drops a file of a type that the editor does not permit (`permitted-attachment-types`) without a message: show a toast.
// Lexxy's own listener on the editor cancels the event before it bubbles here
document.addEventListener("lexxy:file-accept", (event) => {
  if (!event.defaultPrevented) return

  const flash = document.getElementById("flash")
  const template = flash?.querySelector("template[data-toast-template='unsupported_file']")
  if (!template) return

  flash.querySelector("[data-toast]")?.remove()
  flash.append(template.content.cloneNode(true))
})
