module Comments
  class FormPreview < ApplicationViewComponentPreview
    self.default_preview_template = "comments/form_preview/default"

    # @!group States
    def new = render_as_viewer(comment: Comment.new(reply: build_reply))

    def invalid = render_as_viewer(comment: Comment.new(reply: build_reply).tap(&:validate))
    # @!endgroup
  end
end
