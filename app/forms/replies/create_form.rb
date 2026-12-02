module Replies
  class CreateForm < BaseForm
    self.model_name = "Reply"

    after_commit :notify_followers
    after_commit :broadcast_new_reply
    after_commit :analyze_content

    attr_reader :question, :user

    def assign_context(**)
      super
      @question = context[:question]
      @user = context[:user]
    end

    def assign_attributes(attrs)
      super
      @reply = question.replies.build(body:, user:)
    end

    def submit!
      super.tap { reply.subscribe(user) }
    end

    private

    def notify_followers
      ReplyNotifier.with(record: reply).deliver
    end

    def analyze_content
      AnalyzeContentJob.perform_later(reply)
    end

    def broadcast_new_reply
      AnyCable::Rails.broadcasting_to_others do
        Turbo::StreamsChannel.broadcast_remove_to(question, :live, target: "new_replies_marker")
      end
    end
  end
end
