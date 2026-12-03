require_relative "boot"

require "rails"
# Pick the frameworks you want:
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
# require "action_mailbox/engine"
require "action_text/engine"
require "action_view/railtie"
require "action_cable/engine"
require "rails/test_unit/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

# Set up inflections as early as possible to load configs correctly
# See https://github.com/palkan/anyway_config/issues/81
require_relative "initializers/inflections"

# Maintenance mode (MAINTENANCE_MODE=on, see docs/production.md): read-only requests, no recurring jobs.
Rails.env.define_singleton_method(:maintenance?) { ENV["MAINTENANCE_MODE"] == "on" }
ENV["SOLID_QUEUE_SKIP_RECURRING"] = "true" if Rails.env.maintenance?

module RedprintsAdvent
  class Application < Rails::Application
    # Configuration classes (config/configs) are available before initialization
    config.anyway_config.autoload_static_config_path = "config/configs"

    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.2

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Rack middleware is loaded at boot, not autoloaded
    Rails.autoloaders.main.ignore(root.join("app/lib/middleware"))
    require_relative "../app/lib/middleware/maintenance_mode"
    config.middleware.insert_after ActionDispatch::Flash, MaintenanceMode

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # config.eager_load_paths << Rails.root.join("extras")

    # UI locales: the languages of the interface, each with its file in config/locales (rails-i18n has the Rails
    # strings). With more than one, users pick the UI language on the profile page.
    # Content locales (questions, replies) are a separate setting: AppConfig.content_locales.
    config.i18n.available_locales = %i[en ru es]
    config.i18n.default_locale = :en

    # Rails generators configuration
    config.generators do |g|
      g.helper = false
      g.system_tests = nil
      g.test_framework :rspec, view_specs: false, routing_specs: false
      g.fixture_replacement :factory_bot, dir: "spec/factories"
    end

    # General application configuration
    config.app = AppConfig
    config.time_zone = config.app.time_zone
    # Mailers configuration
    config.mailer = MailerConfig
    # SMTP-specific configuration
    config.smtp = SMTPConfig

    if config.app.host
      config.action_controller.default_url_options = config.action_mailer.default_url_options = {
        host: config.app.host,
        port: config.app.port,
        protocol: config.app.ssl? ? "https" : "http"
      }

      config.action_controller.asset_host = config.app.asset_host
      config.action_mailer.asset_host = config.app.asset_host
    end

    config.action_mailer.default_options = config.mailer.to_default_options
    if config.smtp.configured?
      config.action_mailer.delivery_method = :smtp
      config.action_mailer.smtp_settings = config.smtp.to_settings
    end

    config.solid_queue.connects_to = {database: {writing: :queue}}
    config.solid_queue.silence_polling = true
    config.mission_control.jobs.base_controller_class = "AdminController"
    config.mission_control.jobs.http_basic_auth_enabled = false

    config.lookbook_enabled = Rails.env.local? || ENV["LOOKBOOK_ENABLED"] == "true"
    if config.lookbook_enabled
      require "lookbook"

      config.autoload_paths << Rails.root.join("lookbook/previews")
      config.autoload_paths << Rails.root.join("lookbook/lib")
      config.paths["app/views"] << Rails.root.join("lookbook/app/views")
      config.paths["app/controllers"] << Rails.root.join("lookbook/app/controllers")
      config.view_component.previews.paths << Rails.root.join("lookbook/previews")
      config.lookbook.preview_controller = "LookbookController"
      config.lookbook.preview_display_options = {theme: %w[light dark], viewport: %w[desktop mobile]}
    end

    config.turbo.signed_stream_verifier_key = AnyCable.config.secret
  end
end
