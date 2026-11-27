module Personalized
  extend ActiveSupport::Concern

  included do
    helper_method :current_ui
    around_action :switch_ui_locale
  end

  private

  def switch_ui_locale(&)
    I18n.with_locale(current_ui.ui_locale, &)
  end

  def current_ui
    @current_ui ||= current_user ? current_user.ui_settings : User::UISettings.from_locale(preferred_locale)
  end

  def preferred_locale
    languages = http_accept_language.user_preferred_languages

    languages.find { AppConfig.content_locales.include?(it.split("-").first.downcase) } || languages.first
  end
end
