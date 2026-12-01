// Cmd+Enter (Ctrl+Enter) in a rich text editor submits its form. The capture phase runs before Lexxy handles Enter
document.addEventListener("keydown", (event) => {
  if (event.key !== "Enter" || !(event.metaKey || event.ctrlKey)) return

  const form = event.target.closest?.("lexxy-editor")?.closest("form")
  if (!form) return

  event.preventDefault()
  form.requestSubmit()
}, { capture: true })
