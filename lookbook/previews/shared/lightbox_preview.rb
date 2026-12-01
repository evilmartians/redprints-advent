module Shared
  class LightboxPreview < ApplicationViewComponentPreview
    self.default_preview_template = "shared/lightbox_preview/default"

    # @!group States
    def single_image = render_with(body: ActionText::RichText.new(body: "<p>Click the image:</p>#{image_html("1.jpeg")}"))

    def gallery = render_with(body: ActionText::RichText.new(body: %(<p>Click an image, then use the arrows:</p><div class="attachment-gallery attachment-gallery--2">#{image_html("1.jpeg")}#{image_html("2.jpeg")}</div>)))
    # @!endgroup
  end
end
