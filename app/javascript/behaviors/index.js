import { onRuntimeStart } from "turbo-herb"
import poll from "behaviors/poll"
import reactions from "behaviors/reactions"

// Herb behaviors (https://herb-tools.dev): the data attribute that turns an element into the behavior
onRuntimeStart((runtime) => {
  runtime.behaviors.define("data-poll", poll)
  runtime.behaviors.define("data-reaction-pick", reactions)
})
