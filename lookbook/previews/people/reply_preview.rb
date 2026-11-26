module People
  class ReplyPreview < ApplicationViewComponentPreview
    self.default_preview_template = "people/reply_preview/default"

    # @!group States
    def default = render_as_viewer(reply: build_reply)

    def with_image = render_as_viewer(reply: build_reply(body: "<p>My <strong>desk</strong> this morning:</p>#{image_html("1.jpeg")}<p>Not bad, huh?</p>"))

    def long = render_as_viewer(reply: build_reply(body: "<p>I work from a small room under the roof.</p><p>In winter, it is the warmest room in the house, and I can see the snow on the trees from my desk. In the summer, it is too hot, so I move to the kitchen table, which has the best light in the house.</p>"))
    # @!endgroup
  end
end
