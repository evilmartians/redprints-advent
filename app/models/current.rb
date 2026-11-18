class Current < ActiveSupport::CurrentAttributes
  attribute :content_locale, default: -> { AppConfig.default_content_locale }
end
