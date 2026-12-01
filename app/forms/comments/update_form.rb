module Comments
  class UpdateForm < BaseForm
    self.model_name = "Comment"

    def assign_context(**)
      super
      @comment = context[:comment]
    end

    def assign_attributes(attrs)
      super
      comment.body = body
    end
  end
end
