class User::UISettings
  include StoreModel::Model

  WEEK_START_DAYS = [1, 0, 6].freeze

  attribute :content_locale, :string, default: -> { AppConfig.default_content_locale }
  attribute :week_start, :integer, default: 0
  attribute :ui_locale, :string, default: -> { AppConfig.default_ui_locale }

  validates :content_locale, inclusion: {in: -> { AppConfig.content_locales }}, allow_nil: true
  validates :week_start, inclusion: {in: WEEK_START_DAYS}, allow_nil: true
  validates :ui_locale, inclusion: {in: -> { AppConfig.ui_locales }}, allow_nil: true

  def ui_locale = AppConfig.ui_locales.include?(super) ? super : AppConfig.default_ui_locale

  def self.from_locale(locale)
    language = locale.to_s.split(/[-_]/).first&.downcase

    new(
      content_locale: AppConfig.content_locales.include?(language) ? language : AppConfig.default_content_locale,
      week_start: CLDRLite.week_start_for(locale),
      ui_locale: AppConfig.ui_locales.include?(language) ? language : AppConfig.default_ui_locale
    )
  end
end
