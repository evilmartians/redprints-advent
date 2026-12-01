// "Alice is typing…" in a comment thread. The composer (`[data-typing-source]`) whispers to the thread stream (AnyCable
// whispers: client to client, Rails does not see them); the other viewers show the names until the events stop
import cable from "cable"

const SEND_INTERVAL = 3000
const SHOW_FOR = 5000

const states = new WeakMap()

export default {
  connect(element) {
    const { typing: stream, typingId: id, typingName: name } = element.dataset
    const channel = cable.streamFromSigned(stream)
    const panel = element.parentElement
    const state = { channel, panel, typists: new Map(), sentAt: 0 }

    state.unbind = channel.on("message", (message) => receive(element, message))

    state.onChange = (event) => {
      if (!event.target.closest("[data-typing-source]") || Date.now() - state.sentAt < SEND_INTERVAL) return

      state.sentAt = Date.now()
      channel.whisper({ event: "typing", id, name })
    }

    state.onSubmit = (event) => {
      if (!event.target.closest("[data-typing-source]") || !event.detail.success) return

      state.sentAt = 0
      channel.whisper({ event: "typing_stop", id })
    }

    panel.addEventListener("lexxy:change", state.onChange)
    panel.addEventListener("turbo:submit-end", state.onSubmit)
    states.set(element, state)
  },

  disconnect(element) {
    const state = states.get(element)
    if (!state) return

    state.panel.removeEventListener("lexxy:change", state.onChange)
    state.panel.removeEventListener("turbo:submit-end", state.onSubmit)
    state.unbind()
    state.channel.disconnect()
    for (const { timer } of state.typists.values()) clearTimeout(timer)
    states.delete(element)
  }
}

function receive(element, message) {
  const { typists } = states.get(element) ?? {}
  if (!typists || !message?.id) return

  clearTimeout(typists.get(message.id)?.timer)

  if (message.event === "typing") {
    const timer = setTimeout(() => forget(element, message.id), SHOW_FOR)
    typists.set(message.id, { name: message.name, timer })
  } else if (message.event === "typing_stop") {
    typists.delete(message.id)
  } else {
    return
  }

  render(element)
}

function forget(element, id) {
  states.get(element)?.typists.delete(id)
  render(element)
}

// The element stays in the layout when nobody types (empty text), so the composer below does not move
function render(element) {
  const names = [...(states.get(element)?.typists.values() ?? [])].map((typist) => typist.name)
  const { typingOne, typingTwo, typingAll } = element.dataset

  if (names.length === 0) element.textContent = ""
  else if (names.length === 1) element.textContent = typingOne.replace("%{name}", names[0])
  else if (names.length === 2) element.textContent = typingTwo.replace("%{first}", names[0]).replace("%{second}", names[1])
  else element.textContent = typingAll
}
