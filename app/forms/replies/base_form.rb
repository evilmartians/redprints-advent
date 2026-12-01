module Replies
  class BaseForm < ApplicationForm
    attribute :body

    validate :reply_is_valid
    after_commit :notify_mentionees

    attr_reader :reply

    def submit!
      reply.save!
      reply.subscribe(*reply.mentionees)
      reply
    end

    private

    def reply_is_valid
      merge_errors!(reply) unless reply.valid?
    end

    def notify_mentionees
      MentionNotifier.with(record: reply).deliver
    end
  end
end
