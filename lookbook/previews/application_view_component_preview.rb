# @hidden
class ApplicationViewComponentPreview < ViewComponentContrib::Preview::Base
  self.abstract_class = true

  layout "lookbook/preview_layout"

  private

  def render_as_viewer(**locals)
    LookbookController::Current.user = viewer
    render_with(**locals)
  end

  def viewer = @viewer ||= build_user(name: "Eve", avatar: "alien.jpeg", id: 900_100)

  def build_user(name: "Alice", email: "alice@example.com", avatar: nil, id: nil)
    User.new(name:, email:, nickname: name.parameterize(separator: "_")).tap do |user|
      user.avatar.attach(fixture_blob(avatar)) if avatar
      user.id = id
    end
  end

  def build_question(day: 1, title: "Show us your workplace", cover: nil, repliers: [])
    question = Question.new(
      title:,
      body: "Take a photo of the place where you work.",
      publish_date: Date.new(AppConfig.advent_year, 12, day),
      replies_count: repliers.size,
      latest_replies: repliers.first(3).map { Reply.new(user: it) }
    )
    question.cover.attach(fixture_blob(cover)) if cover
    question.id = 900_000 + day
    question.define_singleton_method(:persisted?) { true }
    question
  end

  def build_reply(user: build_user, body: "My desk is a kitchen table, and the view is great.", reactions: [], comments: [], edited_at: nil)
    Reply.new(user:, body:, reactions:, comments:, comments_count: comments.size, question: build_question, created_at: Time.zone.local(AppConfig.advent_year, 12, 1, 16, 5), edited_at:).tap do |reply|
      reply.id = 900_001
      reply.association(:commenters).target = comments.map(&:user)
      reply.define_singleton_method(:persisted?) { true }
    end
  end

  def build_reactions(**users_by_kind)
    reactions = users_by_kind.flat_map do |kind, users|
      users.map { Reaction.new(kind:, user: it, user_id: it.id) }
    end
    reactions.each.with_index(900_200) { |reaction, id| reaction.id = id }
  end

  def build_comment(user: build_user(name: "Bob", avatar: "cat.jpeg", id: 900_101), body: "Kitchen tables are the best desks!", reactions: [], id: 900_301, reply: build_reply, edited_at: nil)
    Comment.new(user:, body:, reactions:, reply:, created_at: Time.zone.local(AppConfig.advent_year, 12, 1, 17, 20), edited_at:).tap do |comment|
      comment.id = id
      comment.define_singleton_method(:persisted?) { true }
      comment.define_singleton_method(:question) { reply&.question }
    end
  end

  def build_reaction_notification(reactable:, user:, kind: "like", created_at: 1.hour.ago, id: 900_500)
    reaction = Reaction.new(kind:, user:, reactable:)

    ReactionNotifier::Notification.new(event: ReactionNotifier.new(record: reaction), recipient: viewer, created_at:).tap do |notification|
      notification.id = id
    end
  end

  def build_comment_notification(comment:, created_at: 1.hour.ago, id: 900_600)
    CommentNotifier::Notification.new(event: CommentNotifier.new(record: comment), recipient: viewer, recipient_id: viewer.id, created_at:).tap do |notification|
      notification.id = id
    end
  end

  def build_reply_notification(reply:, created_at: 1.hour.ago, id: 900_700)
    ReplyNotifier::Notification.new(event: ReplyNotifier.new(record: reply), recipient: viewer, recipient_id: viewer.id, created_at:).tap do |notification|
      notification.id = id
    end
  end

  def build_mention_notification(record:, created_at: 1.hour.ago, id: 900_800)
    MentionNotifier::Notification.new(event: MentionNotifier.new(record:), recipient: viewer, recipient_id: viewer.id, created_at:).tap do |notification|
      notification.id = id
    end
  end

  def image_html(filename) = ActionText::Attachment.from_attachable(fixture_blob(filename)).to_html

  def build_repliers
    [
      build_user(name: "Alice", avatar: "alien.jpeg"),
      build_user(name: "Bob", avatar: "cat.jpeg"),
      build_user(name: "Carol"),
      build_user(name: "Dave")
    ]
  end

  def fixture_blob(filename)
    key = "lookbook/#{filename}"

    ActiveStorage::Blob.find_by(key:) ||
      ActiveStorage::Blob.create_and_upload!(io: Rails.root.join("spec/fixtures/images", filename).open, filename:, key:)
  end
end
