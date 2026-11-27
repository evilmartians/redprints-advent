class AppConfig < ApplicationConfig
  ADVENT_DAYS = [24, 31].freeze
  OAUTH_REGISTRATIONS = %w[open domains closed].freeze

  attr_config :host, :port, :asset_host, :advent_year,
    app_name: "My Advent",
    time_zone: "UTC",
    advent_days: 31,
    content_locales: %w[en es de it fr ru ja pt zh],
    ui_locales: %w[en],
    oauth_registration: "open",
    oauth_registration_domains: [],
    magic_link_ttl: 60,
    invitation_ttl: 7

  coerce_types port: :integer, advent_year: :integer, advent_days: :integer,
    content_locales: {type: :string, array: true},
    ui_locales: {type: :string, array: true},
    oauth_registration_domains: {type: :string, array: true},
    magic_link_ttl: :integer, invitation_ttl: :integer

  required :content_locales, :ui_locales

  on_load do
    raise_validation_error "advent_days must be one of: #{ADVENT_DAYS.join(", ")}" unless ADVENT_DAYS.include?(advent_days)
    raise_validation_error "content_locales must not be empty" if content_locales.empty?
    raise_validation_error "ui_locales must not be empty" if ui_locales.empty?
    raise_validation_error "time_zone must be a time zone name (for example, Europe/Berlin)" unless ActiveSupport::TimeZone[time_zone]
    raise_validation_error "oauth_registration must be one of: #{OAUTH_REGISTRATIONS.join(", ")}" unless OAUTH_REGISTRATIONS.include?(oauth_registration)
    raise_validation_error "oauth_registration_domains must not be empty" if oauth_registration == "domains" && oauth_registration_domains.empty?
  end

  def ssl? = port == 443

  def asset_host
    super || begin
      proto = ssl? ? "https://" : "http://"
      port_addr = ":#{port}" unless port == 443 || port == 80

      "#{proto}#{host}#{port_addr}"
    end
  end

  def advent_year = super || Date.current.year

  def advent_dates = Date.new(advent_year, 12, 1)..Date.new(advent_year, 12, advent_days)

  def default_content_locale = content_locales.first

  def multiple_content_locales? = content_locales.size > 1

  def default_ui_locale = ui_locales.first

  def multiple_ui_locales? = ui_locales.size > 1
end
