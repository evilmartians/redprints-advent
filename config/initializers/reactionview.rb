require "herb/engine/scoped_style/visitor"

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

  # Scoped styles: `<style scoped>` in a template styles only the markup of this template.
  # `:hoist` writes each block once per page (not once per render).
  # See https://herb-tools.dev/language/scoped-styles
  config.engine.visitors.use(Herb::Engine::ScopedStyle::Visitor.new(deliver: :hoist))
end
