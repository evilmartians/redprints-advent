class MentionNotifier < ApplicationNotifier
  recipients do
    notified = record.notifications.where(type: Notification.name).select(:recipient_id)

    User.where(id: record.mentionees.map(&:id)).where.not(id: record.user_id).where.not(id: notified)
  end

  notification_methods do
    def target = record

    def question = record.question
  end
end
