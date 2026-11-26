class ReplyNotifier < ApplicationNotifier
  recipients { record.user.followers }

  notification_methods do
    def target = record

    def question = record.question
  end
end
