class User::UISettings
  include StoreModel::Model

  WEEK_START_DAYS = [1, 0, 6].freeze

  attribute :content_locale, :string
  attribute :week_start, :integer, default: 0
  attribute :ui_locale, :string, default: -> { I18n.default_locale.to_s }
  attribute :auto_translate_content, :boolean, default: false
  attribute :time_zone, :string

  validates :content_locale, inclusion: {in: -> { AppConfig.content_locales }}, allow_blank: true
  validates :week_start, inclusion: {in: WEEK_START_DAYS}, allow_nil: true
  validates :ui_locale, inclusion: {in: -> { I18n.available_locales.map(&:to_s) }}, allow_nil: true
  validates :time_zone, inclusion: {in: -> { TZInfo::Timezone.all_identifiers }}, allow_blank: true

  def ui_locale = I18n.available_locales.map(&:to_s).include?(super) ? super : I18n.default_locale.to_s

  def content_locale = super.presence || ui_locale

  def self.from_locale(locale)
    language = locale.to_s.split(/[-_]/).first&.downcase

    new(
      content_locale: (language if AppConfig.content_locales.include?(language)),
      week_start: CLDRLite.week_start_for(locale),
      ui_locale: (language if I18n.available_locales.map(&:to_s).include?(language))
    )
  end
end
