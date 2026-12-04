(() => {
  if (window.__popoverInvokers) return
  window.__popoverInvokers = true

  const openAutoPopovers = () => Array.from(document.querySelectorAll("[popover]:popover-open")).filter((el) => el.getAttribute("popover") !== "manual")

  document.addEventListener("click", (event) => {
    const invoker = event.target.closest?.("[popovertarget]")
    const target = invoker && document.getElementById(invoker.getAttribute("popovertarget"))

    openAutoPopovers().forEach((popover) => {
      if (popover !== target && !popover.contains(event.target)) popover.hidePopover()
    })

    if (!target || invoker.disabled) return

    const action = invoker.getAttribute("popovertargetaction") || "toggle"
    const open = target.matches(":popover-open")
    if (action === "show" || (action === "toggle" && !open)) target.showPopover()
    else if (open) target.hidePopover()
  })

  document.addEventListener("keydown", (event) => {
    if (event.key === "Escape") openAutoPopovers().forEach((popover) => popover.hidePopover())
  })
})()
