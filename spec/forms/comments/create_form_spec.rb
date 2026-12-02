require "rails_helper"

describe Comments::CreateForm do
  let_it_be(:author) { create(:user) }
  let_it_be(:reply) { create(:reply, user: author) }
  let_it_be(:user) { create(:user) }

  let(:body) { "<p>Same here</p>" }
  let(:form) { described_class.with(reply:, user:).new(body:) }

  let_it_be(:subscription) { create(:subscription, reply:, user: author) }

  describe "#save" do
    specify do
      comment = form.save

      expect(comment).to be_persisted.and have_attributes(reply:, user:, original_locale: nil)
    end

    specify "analyzes the content later" do
      expect { form.save }.to have_enqueued_job(AnalyzeContentJob)
    end

    specify "subscribes the commenter and notifies the subscribers" do
      expect { form.save }.to change(author.notifications, :count).by(1)
        .and not_change(user.notifications, :count)
        .and change(reply.subscriptions.active.where(user:), :count).by(1)
    end

    specify "keeps a subscription that is off" do
      off = create(:subscription, reply:, user:, active: false)

      form.save

      expect(off.reload).not_to be_active
    end

    context "with a mention" do
      let_it_be(:bob) { create(:user) }

      let(:body) { "<p>Same here, #{mention(bob)}</p>" }

      specify "notifies and subscribes the mentioned user" do
        expect { form.save }.to change(bob.notifications.where(type: "MentionNotifier::Notification"), :count).by(1)
          .and change(reply.subscriptions.active.where(user: bob), :count).by(1)
      end

      specify "notifies a mentioned subscriber once, about the mention" do
        create(:subscription, reply:, user: bob)

        expect { form.save }.to change(bob.notifications, :count).by(1)
        expect(bob.notifications.last.type).to eq("MentionNotifier::Notification")
      end

      specify "keeps a subscription that is off" do
        off = create(:subscription, reply:, user: bob, active: false)

        form.save

        expect(off.reload).not_to be_active
      end
    end

    specify "does not notify a subscription that is off" do
      subscription.update!(active: false)

      expect { form.save }.not_to change(Noticed::Notification, :count)
    end

    context "without body" do
      let(:body) { "" }

      specify do
        expect { form.save }.not_to change(Comment, :count)
        expect(form.errors).to include(:body)
      end
    end
  end
end
