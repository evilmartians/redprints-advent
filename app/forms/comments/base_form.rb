module Comments
  class BaseForm < ApplicationForm
    attribute :body

    validate :comment_is_valid
    after_commit :notify_mentionees
    after_commit :broadcast_refresh

    attr_reader :comment

    def submit!
      comment.save!
      reply.subscribe(*comment.mentionees)
      comment
    end

    def reply = comment.reply

    private

    def comment_is_valid
      merge_errors!(comment) unless comment.valid?
    end

    def notify_mentionees
      MentionNotifier.with(record: comment).deliver
    end

    def broadcast_refresh
      AnyCable::Rails.broadcasting_to_others do
        AnyCable.broadcast_adapter.batching do
          Turbo::StreamsChannel.broadcast_action_to(reply, :comments, action: :refresh_frame, target: dom_id(reply, :comments))
          Turbo::StreamsChannel.broadcast_update_to(reply.question, :live, target: dom_id(reply, :comments_label), partial: "comments/label", locals: {count: reply.reload.comments_count, commenters: reply.latest_commenters})
        end
      end
    end
  end
end
