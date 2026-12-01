require "rails_helper"

describe Replies::UpdateForm do
  let_it_be(:user) { create(:user) }
  let_it_be(:bob) { create(:user) }
  let_it_be(:reply) { create(:reply, user:, body: "<p>Old</p>") }

  let(:body) { "<p>New</p>" }
  let(:form) { described_class.with(reply:).new(body:) }

  describe "#save" do
    specify do
      form.save

      expect(reply.reload.body.to_plain_text).to eq("New")
    end

    context "with a new mention" do
      let(:body) { "<p>Ask #{mention(bob)}</p>" }

      specify "notifies and subscribes the mentioned user" do
        expect { form.save }.to change(bob.notifications.where(type: "MentionNotifier::Notification"), :count).by(1)
          .and change(reply.subscriptions.active.where(user: bob), :count).by(1)
      end
    end

    context "without body" do
      let(:body) { "" }

      specify do
        expect(form.save).to be(false)
        expect(form.errors).to include(:body)
        expect(reply.reload.body.to_plain_text).to eq("Old")
      end
    end
  end
end
