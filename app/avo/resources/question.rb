class Avo::Resources::Question < Avo::BaseResource
  class PublishAction < Avo::BaseAction
    self.name = "Publish now"
    self.message = "The question opens in the app at once, before its publish date."

    def fields
      field :notify, as: :boolean, default: false, name: "Notify users",
        help: "Send the new question email to the users who get it (as at midnight). Only for the questions that this action opens."
    end

    def handle(query:, fields:, **)
      query.reject(&:active?).each do |question|
        question.update!(active: true)
        next unless fields[:notify]

        User.find_each do |user|
          next if user.notification_settings.no_questions?

          QuestionMailer.with(user:, question:).published.deliver_later
        end
      end

      succeed "Published"
    end
  end

  class TranslateAction < Avo::BaseAction
    self.name = "Translate"
    self.message = "Translates the title and the body into all the content languages with the LLM. It replaces the translations and corrects the original language in about a minute."

    def handle(query:, **)
      query.each { Question::TranslateJob.perform_later(it) }

      succeed "Translating. Reload the page in a minute."
    end
  end

  class GenerateCoverAction < Avo::BaseAction
    self.name = "Generate cover"
    self.message = "Generates a new cover with the LLM from the title, the body, and your instructions. The new cover replaces the current one in about a minute."

    def fields
      field :prompt, as: :textarea, help: "Extra instructions for the image (optional)"
    end

    def handle(query:, fields:, **)
      query.each { Question::GenerateCoverJob.perform_later(it, fields[:prompt]) }

      succeed "Generating the cover. Reload the page in a minute."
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
    field :original_locale, as: :select, options: -> { AppConfig.content_locales.index_by { CLDRLite.language_name(it) } }, include_blank: true
    field :translations, as: :translations
    field :replies, as: :has_many
  end

  def actions
    action PublishAction
    action TranslateAction
    action GenerateCoverAction
  end
end
