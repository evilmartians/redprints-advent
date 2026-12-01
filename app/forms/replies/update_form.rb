module Replies
  class UpdateForm < BaseForm
    self.model_name = "Reply"

    def assign_context(**)
      super
      @reply = context[:reply]
    end

    def assign_attributes(attrs)
      super
      reply.body = body
    end
  end
end
