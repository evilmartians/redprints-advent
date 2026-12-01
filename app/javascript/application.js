// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo"
import { start } from "@anycable/turbo-stream"
import cable from "cable"

start(cable, { delayedUnsubscribe: true, requestSocketIDHeader: true })

import "morphing"
import "scoped_styles"
import "controllers"
import "reactionview"

import { Runtime } from "reactionview"
import { defineBehaviors } from "behaviors"
import "herb_ext/turbo_streams"

defineBehaviors(Runtime.start({ state: { debounce: 150 } }))
import "lexxy"
