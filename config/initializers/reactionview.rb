require "herb/engine/scoped_style/visitor"
require "herb/engine/component_tags/visitor"

# See https://reactionview.dev/reference/configuration
ReActionView.configure do |config|
  # Rails 8.2 compiles .html.erb with Herb already; this hands the templates to ReActionView
  config.intercept_erb = true

  # Adds debug attributes and the dev tools panel to HTML
  config.debug_mode = Rails.env.development?

  # Reactive templates (state, actions, <Async>, <Lazy>); `:server` is the default mode.
  # A template can override it with `<%# herb:slots client %>`.
  config.slots = true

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
  # See https://herb-tools.dev/language/components
  config.engine.parser_options = {dot_notation_tags: true}
  config.engine.visitors.use(Herb::Engine::ComponentTags::Visitor.new)

  # Scoped styles: `<style scoped>` in a template styles only the markup of this template.
  # `:hoist` writes each block once per page (not once per render).
  # See https://herb-tools.dev/language/scoped-styles
  config.engine.visitors.use(Herb::Engine::ScopedStyle::Visitor.new(deliver: :hoist))
end
