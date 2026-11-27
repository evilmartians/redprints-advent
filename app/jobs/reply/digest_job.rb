class Reply
  class DigestJob < ApplicationJob
    def perform(period_days)
      return unless AppConfig.advent_dates.cover?(Date.current)

      since = period_days.days.ago

      User.find_each do |user|
        next if user.notification_settings.no_digest?

        reply_ids = Reply.missed_from_followees(user, since:).ids
        question_ids = Question.unvisited_by(user, since:).ids

        next if reply_ids.empty? && question_ids.empty?

        DigestMailer.with(user:).missed(reply_ids, question_ids).deliver_later
      end
    end
  end
end
