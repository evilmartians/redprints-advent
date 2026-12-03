require "herb/engine/scoped_style/visitor"
require "herb/engine/component_tags/visitor"
require "herb/engine/runtime/middleware"

# See https://reactionview.dev/reference/configuration
ReActionView.configure do |config|
  # Rails 8.2 compiles .html.erb with Herb already; this hands the templates to ReActionView
  config.intercept_erb = true

  # Adds debug attributes and the dev tools panel to HTML
  config.debug_mode = Rails.env.development?

  # Opt-in reactive templates: only partials with `<%# herb:slots client %>` compile with slots.
  # Global `:server` slots are off (unused, and `deliver_slot_dependencies` re-parses templates per ActionText render).
  config.slots = false

  # Keep `:raise` in tests and `:overlay` in development; turn off validation overlay in production
  config.validation_mode = :none if Rails.env.production?

  # Compile only the app templates with ReActionView. Gem templates (Avo, etc.) use the plain
  # ERB handler
  config.external_template_mode = :skip

  # Silence warnings in tests to reduce noise
  if Rails.env.test?
    Herb::Visitor::Experimental.prepend(Module.new do
      def warn(...) = nil
    end)
  end

  # Component tags: `<Shared.Poll interval="30" />` renders the `shared/poll` partial with these locals.
  # `action_view_helpers: true` parses `link_to`/`image_tag`/etc. as tag nodes so `<style scoped>` scopes them
  # even when global `slots` are off.
  # See https://herb-tools.dev/language/components
  config.engine.parser_options = {dot_notation_tags: true, action_view_helpers: true}
  config.engine.visitors.use(Herb::Engine::ComponentTags::Visitor.new)

  # Scoped styles: `<style scoped>` in a template styles only the markup of this template.
  # `:hoist` writes each block once per page (not once per render).
  # See https://herb-tools.dev/language/scoped-styles
  config.engine.visitors.use(Herb::Engine::ScopedStyle::Visitor.new(deliver: :hoist))
end

# Hoisted `<style scoped>` blocks and client-slot manifests need the Herb runtime middleware.
# ReActionView's railtie only mounts it automatically when `debug_mode`, `:overlay`, or global `slots` is on.
Rails.application.config.middleware.use Herb::Engine::Runtime::Middleware unless Rails.env.development?

# ReActionView's railtie skips booting the embedded Herb dev server when global `slots` are off,
# even though dev tools still connect to it on `HERB_DEV_SERVER_PORT`.
if Rails.env.development? && ReActionView.config.dev_server_enabled?
  Rails.application.server do
    require "herb/dev"

    Herb::Dev.compiler = ReActionView::Slots::DevCompiler.new
    ReActionView::Railtie.boot_dev_server(view_paths: Rails.application.config.paths["app/views"].existent)
  rescue LoadError
    nil
  end
end

# `<%# herb:region comment %>` numbers the client-state regions of a partial (and of the partials inside it) from
# its key, not from the render order: a partial that a Turbo Frame or a Turbo Stream renders on its own gets the
# same region ids as on the page, and does not collide with the regions of the page
Rails.application.config.after_initialize do
  ReActionView.config.engine.visitors.use(HerbExt::RegionVisitor.new)
end
