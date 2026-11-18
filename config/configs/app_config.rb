class AppConfig < ApplicationConfig
  ADVENT_DAYS = [24, 31].freeze

  attr_config :advent_year,
    advent_days: 31,
    content_locales: %w[en es de it fr ru ja pt zh]

  coerce_types advent_year: :integer, advent_days: :integer,
    content_locales: {type: :string, array: true}

  required :content_locales

  on_load do
    raise_validation_error "advent_days must be one of: #{ADVENT_DAYS.join(", ")}" unless ADVENT_DAYS.include?(advent_days)
    raise_validation_error "content_locales must not be empty" if content_locales.empty?
  end

  def advent_year = super || Date.current.year

  def advent_dates = Date.new(advent_year, 12, 1)..Date.new(advent_year, 12, advent_days)

  def default_content_locale = content_locales.first

  def multiple_content_locales? = content_locales.size > 1
end
