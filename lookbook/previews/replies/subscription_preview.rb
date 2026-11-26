module Replies
  class SubscriptionPreview < ApplicationViewComponentPreview
    self.default_preview_template = "replies/subscription_preview/default"

    # @!group States
    def off = render_as_viewer(reply: build_reply, subscribed: false)

    def on = render_as_viewer(reply: build_reply, subscribed: true)
    # @!endgroup
  end
end
