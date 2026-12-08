class Comment::UnreadNotifiedQuery < ApplicationQuery
  def resolve(notifier:, created_at:)
    relation
      .joins(:notifications)
      .where(noticed_events: {type: notifier.name, created_at:})
      .merge(Noticed::Notification.unread)
      .select(:id, "noticed_notifications.recipient_id")
  end
end
