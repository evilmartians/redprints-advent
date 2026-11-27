class DigestMailer < ApplicationMailer
  def missed(reply_ids, question_ids)
    @questions = Question.where(id: question_ids).order(:publish_date).to_a
    @replies = Reply.where(id: reply_ids).includes(:user, :question, :rich_text_body).order(:created_at).group_by(&:question).sort_by { |question, _| question.publish_date }
    return if @questions.empty? && @replies.empty?

    @locale = user.ui_settings.content_locale

    mail(to: user.email, subject: t(".subject", app: AppConfig.app_name))
  end
end
