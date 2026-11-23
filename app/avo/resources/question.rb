class Avo::Resources::Question < Avo::BaseResource
  class PublishAction < Avo::BaseAction
    self.name = "Publish now"
    self.message = "The question opens in the app at once, before its publish date."

    def handle(query:, **)
      query.each { it.update!(active: true) }

      succeed "Published"
    end
  end

  self.default_sort_column = :publish_date
  self.default_sort_direction = :desc

  def fields
    field :id, as: :id
    field :title, as: :text, link_to_record: true
    field :preview, as: :text, as_html: true, only_on: :display do
      link_to "View in the app", main_app.question_path(record), target: "_blank", rel: "noopener"
    end
    field :body, as: :lexxy, attachments_disabled: true
    field :publish_date, as: :date
    field :active, as: :boolean
    field :cover, as: :file, is_image: true
    field :replies_count, as: :number, only_on: :display
    field :original_locale, as: :select, options: -> { AppConfig.content_locales.index_by { CLDRLite.language_name(it) } }
    field :translations, as: :translations
    field :replies, as: :has_many
  end

  def actions
    action PublishAction
  end
end
