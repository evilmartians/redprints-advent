module Comments
  class CreateForm < ApplicationForm
    self.model_name = "Comment"

    attribute :body

    validate :comment_is_valid

    after_commit :notify_subscribers
    after_commit :broadcast_refresh

    attr_reader :reply, :user, :locale, :comment

    def assign_context(**)
      super
      @reply = context[:reply]
      @user = context[:user]
      @locale = context[:locale]
    end

    def assign_attributes(attrs)
      super
      @comment = reply.comments.build(body:, user:, original_locale: locale)
    end

    def submit!
      comment.save!
      reply.subscriptions.find_or_create_by!(user:)
      comment
    end

    private

    def comment_is_valid
      merge_errors!(comment) unless comment.valid?
    end

    def notify_subscribers
      CommentNotifier.with(record: comment).deliver
    end

    def broadcast_refresh
      AnyCable::Rails.broadcasting_to_others do
        AnyCable.broadcast_adapter.batching do
          Turbo::StreamsChannel.broadcast_action_to(reply, :comments, action: :refresh_frame, target: ActionView::RecordIdentifier.dom_id(reply, :comments))
          Turbo::StreamsChannel.broadcast_update_to(reply.question, :live, target: ActionView::RecordIdentifier.dom_id(reply, :comments_label), partial: "comments/label", locals: {count: reply.reload.comments_count})
        end
      end
    end
  end
end
