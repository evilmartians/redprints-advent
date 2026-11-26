module Mailers
  class QuestionMailerPreview < ApplicationMailerPreview
    # @param name "User's name"
    def published(name: "Alice")
      render_email(QuestionMailer.with(user: build_user(name:), question: build_question(day: 4)).published)
    end
  end
end
