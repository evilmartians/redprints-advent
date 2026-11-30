module Questions
  class NewRepliesPreview < ApplicationViewComponentPreview
    self.default_preview_template = "questions/new_replies_preview/default"

    # @!group States
    def hidden = render_with(question: build_question, shown: false)

    def shown = render_with(question: build_question, shown: true)
    # @!endgroup
  end
end
