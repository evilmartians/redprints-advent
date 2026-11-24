module Replies
  class NewPreview < ApplicationViewComponentPreview
    self.default_preview_template = "replies/new_preview/default"

    # @!group States
    def closed = render_with(reply: Reply.new(question: build_question))

    def invalid = render_with(reply: Reply.new(question: build_question).tap(&:validate))
    # @!endgroup
  end
end
