class Avo::Resources::Question < Avo::BaseResource
  def fields
    field :id, as: :id
    field :title, as: :text, link_to_record: true
    field :body, as: :textarea
    field :publish_date, as: :date
    field :cover, as: :file, is_image: true
    field :replies_count, as: :number, only_on: :display
    field :original_locale, as: :select, options: -> { AppConfig.content_locales }
    field :translations, as: :code, language: "javascript", only_on: :display,
      format_using: -> { JSON.pretty_generate(value.as_json) }
    field :replies, as: :has_many
  end
end
