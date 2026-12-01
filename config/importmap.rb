# Pin npm packages by running ./bin/importmap

pin "application"
pin "cable"
pin "morphing"
pin "behaviors"
pin_all_from "app/javascript/herb_ext", under: "herb_ext"
pin "scoped_styles"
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
