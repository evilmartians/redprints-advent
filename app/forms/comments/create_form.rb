module Comments
  class CreateForm < BaseForm
    self.model_name = "Comment"

    after_commit :notify_subscribers

    attr_reader :user, :locale

    def assign_context(**)
      super
      @user = context[:user]
      @locale = context[:locale]
    end

    def assign_attributes(attrs)
      super
      @comment = context[:reply].comments.build(body:, user:, original_locale: locale)
    end

    def submit!
      super.tap { reply.subscribe(user) }
    end

    private

    def notify_subscribers
      CommentNotifier.with(record: comment).deliver
    end
  end
end
