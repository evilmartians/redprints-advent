require "rails_helper"

describe ApplicationNotifier do
  include ActiveJob::TestHelper

  describe "deliver_by :turbo_stream" do
    let_it_be(:user) { create(:user) }
    let_it_be(:reply) { create(:reply, user:) }

    specify "updates the bell of the recipient" do
      expect { perform_enqueued_jobs { deliver(:reaction, reactable: reply) } }
        .to have_broadcasted_turbo_stream_to(user, :notifications, action: :replace, target: "notifications_count")
        .and have_broadcasted_turbo_stream_to(user, :notifications, action: :replace, target: "notifications_list")
    end

    specify "not for a recipient who turned off the notifications" do
      user.update!(notification_bits: User::NotificationSettings::NO_REACTIONS)

      expect { perform_enqueued_jobs { deliver(:reaction, reactable: reply) } }.not_to have_broadcasted_to("#{user.to_gid_param}:notifications")
    end
  end
end
