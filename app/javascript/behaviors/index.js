import { onRuntimeStart } from "turbo-herb"
import lightbox from "behaviors/lightbox"
import poll from "behaviors/poll"
import reactions from "behaviors/reactions"
import toast from "behaviors/toast"
import typing from "behaviors/typing"

// Herb behaviors (https://herb-tools.dev): the data attribute that turns an element into the behavior
onRuntimeStart((runtime) => {
  runtime.behaviors.define("data-lightbox", lightbox)
  runtime.behaviors.define("data-poll", poll)
  runtime.behaviors.define("data-reaction-pick", reactions)
  runtime.behaviors.define("data-toast", toast)
  runtime.behaviors.define("data-typing", typing)
})
