class Reply
  class DigestJob < ApplicationJob
    def perform(period_days)
      since = period_days.days.ago
      advent = (AppConfig.advent_dates.begin..AppConfig.advent_dates.end + period_days).cover?(Date.current)

      User.find_each do |user|
        next if user.notification_settings.no_digest?

        reply_ids = Reply.missed_from_followees(user, since:).ids
        question_ids = advent ? Question.unvisited_by(user, since:).ids : []

        next if reply_ids.empty? && question_ids.empty?

        DigestMailer.with(user:).missed(reply_ids, question_ids).deliver_later
      end
    end
  end
end
