module Personalized
  extend ActiveSupport::Concern

  included do
    around_action :set_ui_preferences

    helper_method :current_ui
  end

  private

  def current_ui
    @current_ui ||= User::UISettings.from_locale(preferred_locale)
  end

  def preferred_locale
    languages = http_accept_language.user_preferred_languages

    languages.find { AppConfig.content_locales.include?(it.split("-").first.downcase) } || languages.first
  end

  def set_ui_preferences(&)
    Current.set(content_locale: current_ui.content_locale, &)
  end
end
