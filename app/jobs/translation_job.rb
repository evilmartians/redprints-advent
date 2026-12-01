class TranslationJob < ApplicationJob
  def perform(record, locale, user)
    TranslatorAgent.translate!(record, to: [locale]) unless record.translated_into?(locale)

    broadcast(record, user, locale:, translated: true)
  rescue RubyLLM::Error
    broadcast(record, user, locale:, translated: false, failed: true)
  end

  private

  def broadcast(record, user, **locals)
    I18n.with_locale(user.ui_settings.ui_locale) do
      Turbo::StreamsChannel.broadcast_update_to(record, user, target: ActionView::RecordIdentifier.dom_id(record, :content), partial: "translations/content", locals: {record:, **locals})
    end
  end
end
