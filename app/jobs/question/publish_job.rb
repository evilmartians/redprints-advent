class Question
  class PublishJob < ApplicationJob
    def perform
      Question.where(active: false).where(publish_date: ..Date.current).find_each do |question|
        question.update!(active: true)

        User.find_each do |user|
          next if user.notification_settings.no_questions?

          QuestionMailer.with(user:, question:).published.deliver_later
        end
      end
    end
  end
end
