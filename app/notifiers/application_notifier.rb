class ApplicationNotifier < Noticed::Event
  deliver_by :turbo_stream, class: "DeliveryMethods::TurboStream" do |config|
    config.stream = -> { [recipient, :notifications] }
    config.partial = "notifications/update"
    config.locals = -> { {count: recipient.notification_feed.count} }
    config.locale = -> { recipient.ui_settings.ui_locale }
  end
end
