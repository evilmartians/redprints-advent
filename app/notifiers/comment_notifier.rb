class CommentNotifier < ApplicationNotifier
  recipients { User.where(id: record.reply.subscriptions.active.select(:user_id)).where.not(id: [record.user_id, *record.mentionees.map(&:id)]) }

  notification_methods do
    def target = record

    def question = record.question
  end
end
