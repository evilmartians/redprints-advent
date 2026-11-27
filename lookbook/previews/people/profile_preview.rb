module People
  class ProfilePreview < ApplicationViewComponentPreview
    self.default_preview_template = "people/profile_preview/default"
    layout "lookbook/page_preview"

    # @!group States
    def default = render_as_viewer(user: bob, following: false, replies:)

    def following = render_as_viewer(user: bob, following: true, replies:)

    def own = render_as_viewer(user: viewer.tap { it.created_at = Time.zone.local(AppConfig.advent_year, 11, 20) }, following: false, replies:)

    def no_replies = render_as_viewer(user: bob, following: false, replies: [])
    # @!endgroup

    private

    def bob = @bob ||= build_user(name: "Bob Cat", avatar: "cat.jpeg", id: 900_101).tap { it.created_at = Time.zone.local(AppConfig.advent_year, 11, 2) }

    def replies = [
      build_reply(user: bob, body: "<p>My <strong>desk</strong> this morning:</p>#{image_html("1.jpeg")}").tap { it.question = build_question(day: 3, title: "Show us your workplace") },
      build_reply(user: bob, body: "Green tea, always. Two cups before noon.").tap { it.question = build_question(day: 2, title: "Coffee or tea?") },
      build_reply(user: bob, body: "<p>I work from a small room under the roof.</p><p>In winter, it is the warmest room in the house, and I can see the snow on the trees from my desk. In the summer, it is too hot, so I move to the kitchen table, which has the best light in the house.</p>").tap { it.question = build_question(day: 1, title: "Where do you work from?") }
    ]
  end
end
