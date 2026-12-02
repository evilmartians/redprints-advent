module Comments
  class CreateForm < BaseForm
    self.model_name = "Comment"

    after_commit :notify_subscribers
    after_commit :analyze_content

    attr_reader :user

    def assign_context(**)
      super
      @user = context[:user]
    end

    def assign_attributes(attrs)
      super
      @comment = context[:reply].comments.build(body:, user:)
    end

    def submit!
      super.tap { reply.subscribe(user) }
    end

    private

    def analyze_content
      AnalyzeContentJob.perform_later(comment)
    end

    def notify_subscribers
      CommentNotifier.with(record: comment).deliver
    end
  end
end
