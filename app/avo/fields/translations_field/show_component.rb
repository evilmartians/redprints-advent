class Avo::Fields::TranslationsField::ShowComponent < Avo::Fields::ShowComponent
  def sanitized(text)
    helpers.sanitize text, tags: ActionText::ContentHelper.allowed_tags, attributes: ActionText::ContentHelper.allowed_attributes
  end
end
