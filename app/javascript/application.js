// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo"
import { start } from "@anycable/turbo-stream"
import cable from "cable"

start(cable, { delayedUnsubscribe: true, requestSocketIDHeader: true, presence: true })

import "morphing"
import "editor"
import "time_zone"
import "controllers"
import "reactionview"
import "turbo-herb"
import "behaviors"
import "lexxy"
