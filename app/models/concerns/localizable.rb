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
        if reflect_on_association(:"rich_text_#{name}")
          define_method(:"localized_rich_#{name}") { |locale| localized_rich_text(name, locale) }
        else
          define_method(:"localized_#{name}") { |locale| localized(name, locale) }
        end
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
