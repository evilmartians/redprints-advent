module Replies
  class CreateForm < ApplicationForm
    self.model_name = "Reply"

    attribute :body

    validate :reply_is_valid
    after_commit :notify_followers

    attr_reader :question, :user, :locale, :reply

    def assign_context(**)
      super
      @question = context[:question]
      @user = context[:user]
      @locale = context[:locale]
    end

    def assign_attributes(attrs)
      super
      @reply = question.replies.build(body:, user:, original_locale: locale)
    end

    def submit!
      reply.save!
      reply.subscribe(user)
      reply
    end

    private

    def reply_is_valid
      merge_errors!(reply) unless reply.valid?
    end

    def notify_followers
      ReplyNotifier.with(record: reply).deliver
    end
  end
end
