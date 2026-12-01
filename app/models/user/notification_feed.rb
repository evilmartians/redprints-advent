class User::NotificationFeed
  def initialize(user)
    @user = user
  end

  def groups(limit: 20) # :slop:
    notifications = unread.includes(event: :record).order(created_at: :desc, id: :desc).limit(limit * 5).to_a
    records = notifications.map(&:record)

    author = {user: {avatar_attachment: :blob}}
    ActiveRecord::Associations::Preloader.new(records: records.grep(Reaction), associations: [author, {reactable: :question}]).call
    ActiveRecord::Associations::Preloader.new(records: records.grep(Comment), associations: [author, :rich_text_body, :question, {reply: :user}]).call
    ActiveRecord::Associations::Preloader.new(records: records.grep(Reply), associations: [author, :rich_text_body, :question]).call

    notifications.group_by { group_key(it.record) || it.id }.values.first(limit)
  end

  def count
    rows = unread.joins(:event).pluck(:id, "noticed_events.record_type", "noticed_events.record_id")
    reactables = Reaction.where(id: rows.filter_map { |_, type, id| id if type == "Reaction" }).to_h { [it.id, group_key(it)] }

    rows.map { |id, type, record_id| (type == "Reaction") ? reactables[record_id] : id }.uniq.size
  end

  def mark_as_read(notification)
    record = notification.record
    scope = record.is_a?(Reaction) ? unread.where(event: Noticed::Event.where(record: Reaction.where(reactable: record.reactable))) : unread.where(id: notification.id)

    scope.mark_as_read
  end

  def mark_all_as_read = unread.mark_as_read

  private

  attr_reader :user

  def unread = user.notifications.unread

  def group_key(record)
    [record.reactable_type, record.reactable_id] if record.is_a?(Reaction)
  end
end
