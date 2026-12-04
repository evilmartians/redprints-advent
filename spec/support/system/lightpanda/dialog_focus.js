(() => {
  if (window.__dialogFocus) return
  window.__dialogFocus = true

  const focusable = "[autofocus], button, [href], input, select, textarea, [tabindex]:not([tabindex='-1'])"
  const showModal = HTMLDialogElement.prototype.showModal

  HTMLDialogElement.prototype.showModal = function () {
    showModal.call(this)
    const target = this.querySelector("[autofocus]") || this.querySelector(focusable)
    if (target && !this.contains(document.activeElement)) target.focus()
  }
})()
