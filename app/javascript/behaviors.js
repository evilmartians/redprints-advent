import { Runtime } from "reactionview"

// A reaction button (a chip in the row, or a kind in the picker) updates the client state of its chip right away:
// the pressed state, the counter, and the chip itself (hidden while its counter is zero)
const reactionPick = {
  connect(element) {
    element.addEventListener("click", toggleReaction)
  },

  disconnect(element) {
    element.removeEventListener("click", toggleReaction)
  }
}

function toggleReaction(event) {
  const button = event.currentTarget
  const chip = document.getElementById(button.dataset.reactionPick)
  const state = Runtime.get()?.state

  if (!chip || !state) return

  const pressed = state.getState("pressed_reaction", { scope: chip }) === true

  state.setState({ pressed_reaction: !pressed }, { scope: chip })
  state.increment("reaction_count", { scope: chip, by: pressed ? -1 : 1 })
  button.setAttribute("aria-pressed", String(!pressed))
  button.closest("[popover]")?.hidePopover()

  if (chip.contains(button)) hideWhoUntilLeave(chip)
}

// The tooltip of who reacted hides on a click, until the pointer leaves the chip
function hideWhoUntilLeave(chip) {
  chip.setAttribute("data-who-hidden", "")
  chip.addEventListener("mouseleave", () => chip.removeAttribute("data-who-hidden"), { once: true })
}

export function defineBehaviors(runtime) {
  runtime.behaviors.define("data-reaction-pick", reactionPick)
}
