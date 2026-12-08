require "rails_helper"

describe Comment::DigestJob do
  let(:year) { AppConfig.advent_year }

  let_it_be(:subscriber) { create(:user, notification_bits: User::NotificationSettings::COMMENT_EMAILS) }
  let_it_be(:other_subscriber) { create(:user, notification_bits: User::NotificationSettings::COMMENT_EMAILS) }
  let_it_be(:opted_out) { create(:user) }
  let_it_be(:reply) { create(:reply) }

  before_all { reply.subscribe(subscriber, other_subscriber, opted_out) }

  let(:perform) { travel_to(Time.zone.local(year, 12, 10, 12, 12)) { described_class.perform_now(5) } }

  specify "sends the comments of the previous five minutes" do
    first = travel_to(Time.zone.local(year, 12, 10, 12, 5)) { deliver(:comment, reply:).record }
    second = travel_to(Time.zone.local(year, 12, 10, 12, 9, 59)) { deliver(:comment, reply:).record }
    travel_to(Time.zone.local(year, 12, 10, 12, 4, 59)) { deliver(:comment, reply:).record }
    travel_to(Time.zone.local(year, 12, 10, 12, 10)) { deliver(:comment, reply:).record }

    expect { perform }.to have_enqueued_mail(DigestMailer, :comments).with(params: {user: subscriber}, args: [[first.id, second.id]])
      .and have_enqueued_mail(DigestMailer, :comments).with(params: {user: other_subscriber}, args: [[first.id, second.id]])
      .and have_enqueued_mail(DigestMailer, :comments).exactly(2).times
  end
end
