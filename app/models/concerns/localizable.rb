module Localizable
  extend ActiveSupport::Concern

  included do
    class_attribute :translatable_attributes, instance_writer: false, default: [].freeze

    attribute :translations, Translation.to_array_type
    attribute :original_locale, :string, default: -> { AppConfig.default_content_locale }

    validates :original_locale, presence: true

    before_update :drop_translations, if: :stale_translations?
  end

  class_methods do
    def rich_text_attribute?(name) = reflect_on_association(:"rich_text_#{name}").present?

    def translates(*names)
      self.translatable_attributes = names.map(&:to_s).freeze

      names.each do |name|
        if rich_text_attribute?(name)
          define_method(:"localized_rich_#{name}") { |locale| localized_rich_text(name, locale) }
        else
          define_method(:"localized_#{name}") { |locale| localized(name, locale) }
        end
      end
    end
  end

  def translatable_fields
    translatable_attributes.map do |name|
      value = self.class.rich_text_attribute?(name) ? public_send(name)&.body&.to_html : public_send(name)
      {name:, value:}
    end
  end

  def add_translated_field(field, value, locale)
    translation = translation_for(locale) || Translation.new(locale:).tap { translations << it }
    translation.fields[field] = value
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
    original = public_send(name)&.body
    return original if original_locale == locale.to_s

    translated = translation_for(locale)&.fields&.dig(name.to_s).presence
    translated ? ActionText::Content.new(translated) : original
  end

  private

  def stale_translations?
    return false if will_save_change_to_attribute?(:translations)

    translatable_attributes.any? do |name|
      self.class.rich_text_attribute?(name) ? public_send(:"rich_text_#{name}")&.changed? : will_save_change_to_attribute?(name)
    end
  end

  def drop_translations
    self.translations = []
  end
end
