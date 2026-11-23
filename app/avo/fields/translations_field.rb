class Avo::Fields::TranslationsField < Avo::Fields::BaseField
  def locales = AppConfig.content_locales.reject { it == record&.original_locale }

  def attribute_names = record.class.translatable_attributes

  def rich_text?(name) = record.class.reflect_on_association(:"rich_text_#{name}").present?

  def translated_value(locale, name) = record.translation_for(locale)&.fields&.dig(name)

  def to_permitted_param = [{"#{id}": {}}]

  def fill_field(record, key, value, params)
    record.translations = value.to_h.filter_map do |locale, fields|
      fields = fields.to_h.reject { |_, text| ActionText::Content.new(text.to_s).to_plain_text.blank? }
      Translation.new(locale:, fields:) if fields.present?
    end

    record
  end
end
