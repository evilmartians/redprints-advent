class QuestionMailer < ApplicationMailer
  def published
    @question = params.fetch(:question)
    @locale = user.ui_settings.content_locale

    mail(to: user.email, subject: t(".subject", app: AppConfig.app_name, day: @question.publish_date.day))
  end
end
