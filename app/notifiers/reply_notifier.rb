class ReplyNotifier < ApplicationNotifier
  recipients { record.user.followers.where.not(id: record.mentionees.map(&:id)) }

  notification_methods do
    def target = record

    def question = record.question
  end
end
