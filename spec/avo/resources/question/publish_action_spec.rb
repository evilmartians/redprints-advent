require "rails_helper"

describe Avo::Resources::Question::PublishAction do
  subject(:action) { described_class.new }

  let_it_be(:question) { create(:question, active: false) }
  let_it_be(:published) { create(:question, active: true) }

  before_all do
    create(:user, notification_bits: 0)
    create(:user, notification_bits: User::NotificationSettings::NO_QUESTIONS)
  end

  describe "#handle" do
    specify do
      expect { action.handle(query: [question], fields: {notify: false}) }.to change { question.reload.active }.to(true)
      expect(ActionMailer::MailDeliveryJob).not_to have_been_enqueued

      expect(action.response[:messages]).to include(hash_including(type: :success))
    end

    specify "with notify" do
      expect { action.handle(query: [question, published], fields: {notify: true}) }.to change { question.reload.active }.to(true)
        .and have_enqueued_mail(QuestionMailer, :published).with(params: hash_including(question:), args: []).exactly(:once)
        .and have_enqueued_mail(QuestionMailer, :published).exactly(:once)
    end
  end
end
