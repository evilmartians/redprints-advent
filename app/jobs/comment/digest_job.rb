class Comment
  class DigestJob < ApplicationJob
    def perform(period_minutes)
      period = period_minutes.minutes
      now = Time.current.to_i
      till = Time.zone.at(now - now % period.to_i)

      comment_ids = Comment::UnreadNotifiedQuery.resolve(notifier: CommentNotifier, created_at: (till - period)...till)
        .group_by(&:recipient_id).transform_values { it.map(&:id) }

      User.where(id: comment_ids.keys).find_each do |user|
        next unless user.notification_settings.comment_emails?

        DigestMailer.with(user:).comments(comment_ids[user.id]).deliver_later
      end
    end
  end
end
