module About
  class IndexPreview < ApplicationViewComponentPreview
    self.default_preview_template = "about/index_preview/default"
    layout "lookbook/page_preview"

    # @!group Locales
    def russian = render_as_viewer(locale: :ru)

    def spanish = render_as_viewer(locale: :es)

    def fallback = render_as_viewer(locale: :en)
    # @!endgroup
  end
end
