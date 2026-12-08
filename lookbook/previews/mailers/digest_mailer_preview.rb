module Mailers
  class DigestMailerPreview < ApplicationMailerPreview
    # @param name "User's name"
    def missed(name: "Alice")
      reply_ids = Reply.order("RANDOM()").limit(3).ids
      question_ids = Question.order("RANDOM()").limit(2).ids

      render_email(DigestMailer.with(user: build_user(name:)).missed(reply_ids, question_ids))
    end

    # @param name "User's name"
    def comments(name: "Alice")
      comment_ids = Comment.order("RANDOM()").limit(4).ids

      render_email(DigestMailer.with(user: build_user(name:)).comments(comment_ids))
    end
  end
end
