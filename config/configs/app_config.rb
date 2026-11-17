# Global app settings: config/app.yml, credentials, or env vars (APP_*).
# See https://github.com/palkan/anyway_config
class AppConfig < ApplicationConfig
  # Content locales: the languages of questions, replies, and their translations.
  # The UI language is separate (I18n, config/locales).
  # Set as a comma-separated list in env vars: APP_CONTENT_LOCALES=en,es
  attr_config content_locales: %w[en es de it fr ru ja pt zh]

  coerce_types content_locales: {type: :string, array: true}

  required :content_locales

  on_load do
    raise_validation_error "content_locales must not be empty" if content_locales.empty?
  end

  # The default content locale is the first one in the list
  def default_content_locale = content_locales.first

  def multiple_content_locales? = content_locales.size > 1
end
