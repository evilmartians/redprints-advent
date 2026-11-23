# Content in several locales (content locales, see AppConfig.content_locales; not the UI locale).
#
# The record keeps its text in the original locale (`original_locale`) in the usual attributes.
# Translations into other locales go to the `translations` JSON column (see Translation).
# A rich text attribute (has_rich_text) keeps its translations as HTML: read it with `localized_rich_text`.
#
#   class Question < ApplicationRecord
#     include Localizable
#     translates :title, :body
#   end
#
#   question.localized(:title, :es) #=> the Spanish title, or the original title if there is no translation
#   question.localized_title(:es)     #=> the same
module Localizable
  extend ActiveSupport::Concern

  included do
    class_attribute :translatable_attributes, instance_writer: false, default: [].freeze

    attribute :translations, Translation.to_array_type
    attribute :original_locale, :string, default: -> { AppConfig.default_content_locale }

    validates :original_locale, presence: true
  end

  class_methods do
    def translates(*names)
      self.translatable_attributes = names.map(&:to_s).freeze

      names.each do |name|
        define_method(:"localized_#{name}") { |locale| localized(name, locale) }
      end
    end
  end

  def translation_for(locale)
    translations.find { it.locale == locale.to_s }
  end

  def translated_into?(locale)
    original_locale == locale.to_s || translation_for(locale).present?
  end

  def localized(name, locale)
    original = public_send(name)
    return original if original_locale == locale.to_s

    translation_for(locale)&.fields&.dig(name.to_s).presence || original
  end

  def localized_rich_text(name, locale)
    original = public_send(name)
    return original if original_locale == locale.to_s

    translated = translation_for(locale)&.fields&.dig(name.to_s).presence
    translated ? ActionText::Content.new(translated) : original
  end
end
