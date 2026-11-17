# Per-request attributes. See https://api.rubyonrails.org/classes/ActiveSupport/CurrentAttributes.html
class Current < ActiveSupport::CurrentAttributes
  # The language to show content (questions, replies) in. See AppConfig.content_locales.
  # It is separate from the UI language (I18n.locale).
  attribute :content_locale, default: -> { AppConfig.default_content_locale }
end
