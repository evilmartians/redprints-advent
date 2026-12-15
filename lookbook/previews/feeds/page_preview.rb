module Feeds
  class PagePreview < ApplicationViewComponentPreview
    self.default_preview_template = "feeds/page_preview/default"
    layout "lookbook/page_preview"

    def default = render_as_viewer(page: PreviewPage.new(replies, [build_reply]))

    def last_page = render_as_viewer(page: PreviewPage.new(replies.last(2), []))

    def empty = render_as_viewer(page: PreviewPage.new([], []))

    private

    def replies
      alice, bob, carol = build_repliers
      question = build_question(day: 3, title: "What’s the first thing you do on a winter morning?")
      morning = Time.zone.local(AppConfig.advent_year, 12, 3, 9, 15)

      [
        build_reply(user: alice, body: "I put the kettle on and check the footprints in the snow. This morning a fox had beaten me to the garden.").tap do |reply|
          reply.question = question
          reply.created_at = morning
        end,
        build_reply(user: bob, body: "<p>My desktop wallpaper is a close-up of Jupiter.</p>#{image_html("1.jpeg")}<p>It makes my little desk feel a lot bigger.</p>").tap do |reply|
          reply.created_at = morning - 1.hour
        end,
        build_reply(user: carol, body: "Feed the cat. He makes sure I remember.").tap do |reply|
          reply.question = question
          reply.created_at = morning - 2.hours
        end
      ]
    end
  end
end
