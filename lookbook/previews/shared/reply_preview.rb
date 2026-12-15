module Shared
  class ReplyPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/reply_preview/default"

    def profile = render_as_viewer(reply:, options: {})

    def feed = render_as_viewer(reply:, options: {variant: :feed})

    def author_with_fade = render_as_viewer(reply:, options: {show_author: true})

    def long_labels
      user = build_user(name: "Alexandra Fernández de la Torre")
      question = build_question(day: 8, title: "What’s one small change you made to your workspace this year that you wish you’d tried sooner?")
      render_as_viewer(reply: build_reply(user:).tap { it.question = question }, options: {variant: :feed})
    end

    private

    def reply
      build_reply(user: build_user(name: "Bob", avatar: "cat.jpeg"), body: "<p>My desktop wallpaper is a close-up of Jupiter.</p>#{image_html("1.jpeg")}<p>It makes my little desk feel a lot bigger.</p>")
    end
  end
end
