module Profiles
  class NotificationSettingsPreview < ApplicationViewComponentPreview
    self.default_preview_template = "profiles/notification_settings_preview/default"

    # @!group States
    def all_on = render_as_viewer(user: build_user)

    def questions_off = render_as_viewer(user: build_user.tap { it.notification_bits = User::NotificationSettings::NO_QUESTIONS })

    def comment_emails_on = render_as_viewer(user: build_user.tap { it.notification_bits = User::NotificationSettings::COMMENT_EMAILS })
    # @!endgroup
  end
end
