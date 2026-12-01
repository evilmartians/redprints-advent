import { StreamActions } from "@hotwired/turbo"
import { Runtime } from "reactionview"

// <turbo-stream action="herb_state" target="..." values='{"reaction_count":3}'> (or `targets`, a CSS selector)
// sets the client state of the Herb template around each target element
StreamActions.herb_state = function () {
  const state = Runtime.get()?.state
  if (!state) return

  const values = JSON.parse(this.getAttribute("values"))

  for (const element of this.targetElements) state.setState(values, { scope: element })
}
