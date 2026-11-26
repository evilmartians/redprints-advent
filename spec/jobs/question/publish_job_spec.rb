require "rails_helper"

describe Question::PublishJob do
  around { |ex| AppConfig.with(time_zone: "Europe/Berlin") { Time.use_zone("Europe/Berlin", &ex) } }

  let(:year) { AppConfig.advent_year }

  it "marks today's question as active and notifies users" do
    create(:question, publish_date: "#{year}-12-03", active: true)
    today_question = create(:question, publish_date: "#{year}-12-04", active: false)
    create(:question, publish_date: "#{year}-12-05", active: false)

    create(:user, notification_bits: 0)
    create(:user, notification_bits: User::NotificationSettings::NO_REACTIONS)
    create(:user, notification_bits: User::NotificationSettings::NO_QUESTIONS)

    travel_to Time.utc(year, 12, 3, 23, 5, 0) do
      expect { described_class.perform_now }.to change(Question.active, :count).by(1)
        .and have_enqueued_mail(QuestionMailer, :published).exactly(2).times

      expect(today_question.reload).to be_active
    end
  end
end
