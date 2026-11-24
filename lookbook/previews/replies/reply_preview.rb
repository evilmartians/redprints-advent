module Replies
  class ReplyPreview < ApplicationViewComponentPreview
    self.default_preview_template = "replies/reply_preview/default"

    # @!group States
    def default = render_with(reply: build_reply, editable: false)

    def with_avatar = render_with(reply: build_reply(user: build_user(name: "Bob", avatar: "cat.jpeg")), editable: false)

    def long = render_with(reply: build_reply(body: "<p>I work from a small room under the roof.</p><p>In winter, it is the warmest room in the house, and I can see the snow on the trees from my desk.</p>"), editable: false)

    def with_image = render_with(reply: build_reply(body: "<p>My <strong>desk</strong> this morning:</p>#{image_html("1.jpeg")}"), editable: false)

    def own = render_with(reply: build_reply, editable: true)
    # @!endgroup
  end
end
