module Translations
  class ContentPreview < ApplicationViewComponentPreview
    self.default_preview_template = "translations/content_preview/default"

    # @!group States
    def own_language = render_as_viewer(record: build_reply)

    def other_language = render_as_viewer(record: russian_reply)

    def own_post = render_as_viewer(record: russian_reply, own: true)

    def translated = render_as_viewer(record: russian_reply.tap { it.translations = [{locale: "en", fields: {"body" => "<p>My desk is a kitchen table, and the view is great.</p>"}}] })
    # @!endgroup

    private

    def russian_reply = build_reply(body: "<p>Мой стол — кухонный, и вид отличный.</p>").tap { it.original_locale = "ru" }
  end
end
