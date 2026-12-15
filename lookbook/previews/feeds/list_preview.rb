module Feeds
  class ListPreview < ApplicationViewComponentPreview
    self.default_preview_template = "feeds/list_preview/default"

    def default = render_as_viewer(page: PreviewPage.new(replies, [build_reply]))

    def last_page = render_as_viewer(page: PreviewPage.new(replies, []))

    private

    def replies
      build_repliers.first(2).map.with_index do |user, index|
        build_reply(user:, body: ["My desk is a kitchen table, and the view is great.", "I work in the library down the street."][index])
      end
    end
  end
end
