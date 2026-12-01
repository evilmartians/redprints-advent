require "rails_helper"

describe Comments::UpdateForm do
  let_it_be(:reply) { create(:reply) }
  let_it_be(:user) { create(:user) }
  let_it_be(:bob) { create(:user) }
  let_it_be(:comment) { create(:comment, reply:, user:, body: "<p>Old</p>") }

  let(:body) { "<p>New</p>" }
  let(:form) { described_class.with(comment:).new(body:) }

  describe "#save" do
    specify do
      expect { form.save }.to have_broadcasted_turbo_stream_to(reply, :comments, action: :refresh_frame, target: "comments_reply_#{reply.id}")
      expect(comment.reload.body.to_plain_text).to eq("New")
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
        expect(comment.reload.body.to_plain_text).to eq("Old")
      end
    end
  end
end
