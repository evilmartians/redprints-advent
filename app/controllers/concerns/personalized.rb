module Personalized
  extend ActiveSupport::Concern

  included do
    helper_method :current_ui, :detected_time_zone
    around_action :switch_ui_locale
    around_action :switch_time_zone
  end

  private

  def switch_ui_locale(&)
    I18n.with_locale(current_ui.ui_locale, &)
  end

  def switch_time_zone(&)
    Time.use_zone(find_time_zone(current_ui.time_zone) || detected_time_zone, &)
  end

  def detected_time_zone
    @detected_time_zone ||= find_time_zone(cookies[:time_zone]) || Time.find_zone!(AppConfig.time_zone)
  end

  def find_time_zone(name)
    ActiveSupport::TimeZone[name] if name.present?
  end

  def current_ui
    @current_ui ||= current_user ? current_user.ui_settings : User::UISettings.from_locale(preferred_locale)
  end

  def preferred_locale
    languages = http_accept_language.user_preferred_languages

    languages.find { AppConfig.content_locales.include?(it.split("-").first.downcase) } || languages.first
  end
end
