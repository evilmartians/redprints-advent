class Avo::Fields::TranslationsField::EditComponent < Avo::Fields::EditComponent
  def input_name(locale, name) = "#{form.object_name}[#{@field.id}][#{locale}][#{name}]"
end
