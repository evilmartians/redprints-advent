require "rails_helper"

describe Reply::DigestJob do
  let(:year) { AppConfig.advent_year }

  let_it_be(:bob) { create(:user) }
  let_it_be(:follower) { create(:user) }
  let_it_be(:question) { create(:question, publish_day: 5) }
  let_it_be(:reply) { travel_to(Time.zone.local(AppConfig.advent_year, 12, 9, 12)) { create(:reply, question:, user: bob) } }

  before_all { follower.follows.create!(followee: bob) }

  context "in December" do
    around { |ex| travel_to(Time.zone.local(year, 12, 10, 9), &ex) }

    specify "sends the missed answers and the new questions" do
      new_question = create(:question, publish_day: 9)
      create(:question, publish_day: 8)
      create(:user, notification_bits: User::NotificationSettings::NO_DIGEST)

      expect { described_class.perform_now(2) }.to have_enqueued_mail(DigestMailer, :missed).with(params: {user: follower}, args: [[reply.id], [new_question.id]])
        .and have_enqueued_mail(DigestMailer, :missed).with(params: {user: bob}, args: [[], [new_question.id]])
        .and have_enqueued_mail(DigestMailer, :missed).exactly(2).times
    end

    specify "skips a user with nothing new" do
      question.visit!(follower)

      expect { described_class.perform_now(2) }.not_to have_enqueued_mail(DigestMailer, :missed)
    end
  end

  specify "only in December" do
    travel_to(Time.zone.local(year, 11, 30, 9)) do
      expect { described_class.perform_now(2) }.not_to have_enqueued_mail(DigestMailer, :missed)
    end
  end
end
