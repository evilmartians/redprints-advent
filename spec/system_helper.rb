require "rails_helper"

require "capybara/cuprite"
require "capybara/thruster"
require "capybara/email/rspec"
require "capybara-lightpanda"

Capybara::Lightpanda.configure do |config|
  config.window_size = [1400, 1400]
  config.browser_path = ENV["LIGHTPANDA_PATH"]
end

Capybara::Lightpanda::Browser.prepend(Module.new do
  shims = Rails.root.glob("spec/support/system/lightpanda/*.js").map(&:read)

  private define_method(:register_auto_scripts) {
    super()
    shims.each do |source|
      page_command("Page.addScriptToEvaluateOnNewDocument", source:)
      page_command("Runtime.evaluate", expression: source)
    end
  }
end)

# Don't wait too long in `have_xyz` matchers
Capybara.default_max_wait_time = 2
# Specify the port to use (for easier debugging)
Capybara.server_port = 3002
# Run Puma (with multiple threads to speed up assets serving) behind Thruster with the AnyCable server
Capybara.server = :thruster, {
  debug: ENV["DEBUG"] == "1",
  puma_options: {Silent: true, Threads: "5:5"},
  env: {
    "ANYCABLE_SECRET" => "test",
    "ANYCABLE_BROADCAST_ADAPTER" => "http",
    "ANYCABLE_HTTP_BROADCAST_PORT" => "8090",
    "ANYCABLE_TURBO_STREAMS" => "true",
    "ANYCABLE_NORPC" => "true",
    "ANYCABLE_JWT_FORCE" => "true",
    "ANYCABLE_PRESETS" => "broker"
  }
}
# Connect AnyCable to the Capybara Thruster server
AnyCable.config.http_broadcast_url = "http://localhost:8090/_broadcast"
AnyCable::Rails.extend_adapter!(ActionCable.server.pubsub)

RSpec.configure do |config|
  config.include AuthTestHelper::System, type: :system
  config.include ActiveJob::TestHelper, type: :system

  config.prepend_before(:each, type: :system) do |example|
    OmniAuth.config.test_mode = false

    next driven_by(:lightpanda) if ENV["BROWSER"] == "lightpanda" && !example.metadata[:chrome]

    driven_by :cuprite,
      screen_size: [1400, 1400],
      options: {
        headless: ENV["HEADY"].blank?,
        slowmo: ENV["SLOWMO"].presence&.to_f,
        browser_path: ENV["BROWSER_PATH"],
        browser_options: ENV["DOCKER"] ? {"no-sandbox" => nil} : {}
      }.compact
  end

  config.append_after(:each, type: :system) do
    OmniAuth.config.test_mode = true
  end

  # # Make sure host and port are set correctly in the app for system specs only
  config.around(:each, type: :system) do |example|
    url_options = Rails.application.default_url_options
    mailer_url_options = ActionMailer::Base.default_url_options
    controller_url_options = ActionController::Base.default_url_options
    mailer_asset_host = ActionMailer::Base.asset_host

    server_options = {host: Capybara.server_host, port: Capybara.server_port}
    Rails.application.default_url_options = url_options.merge(server_options)
    ActionMailer::Base.default_url_options = mailer_url_options.merge(server_options)
    ActionController::Base.default_url_options = controller_url_options.merge(server_options)
    ActionMailer::Base.asset_host = "http://#{Capybara.server_host}:#{Capybara.server_port}"

    example.run
  ensure
    Rails.application.default_url_options = url_options
    ActionMailer::Base.default_url_options = mailer_url_options
    ActionController::Base.default_url_options = controller_url_options
    ActionMailer::Base.asset_host = mailer_asset_host
  end

  config.after(:suite) do
    ActionDispatch::SystemTesting.rotate_screenshots
  end
end
