class User::UISettings
  include StoreModel::Model

  WEEK_START_DAYS = [1, 0, 6].freeze

  attribute :content_locale, :string, default: -> { AppConfig.default_content_locale }
  attribute :week_start, :integer, default: 0

  validates :content_locale, inclusion: {in: -> { AppConfig.content_locales }}, allow_nil: true
  validates :week_start, inclusion: {in: WEEK_START_DAYS}, allow_nil: true

  def self.from_locale(locale)
    language = locale.to_s.split(/[-_]/).first&.downcase

    new(
      content_locale: AppConfig.content_locales.include?(language) ? language : AppConfig.default_content_locale,
      week_start: CLDRLite.week_start_for(locale)
    )
  end
end
