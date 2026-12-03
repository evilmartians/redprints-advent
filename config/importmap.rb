# Pin npm packages by running ./bin/importmap

pin "application"
pin "cable"
pin "morphing"
pin "editor"
pin "time_zone"
pin "turbo-herb"
pin_all_from "app/javascript/behaviors", under: "behaviors"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "lexxy", to: "lexxy.js"
pin "@rails/activestorage", to: "activestorage.esm.js"
pin "@anycable/turbo-stream", to: "@anycable--turbo-stream.js" # @0.8.1
pin "@anycable/web", to: "@anycable--web.js" # @1.1.2
pin "@hotwired/turbo", to: "@hotwired--turbo.js" # @8.0.23
pin "@anycable/core", to: "@anycable--core.js" # @1.1.8
pin "nanoevents" # @9.1.0
pin "avo/application", preload: false
