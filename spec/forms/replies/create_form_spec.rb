require "rails_helper"

describe Replies::CreateForm do
  let_it_be(:question) { create(:question) }
  let_it_be(:user) { create(:user) }

  let(:body) { "<p>War and Peace</p>" }
  let(:form) { described_class.with(question:, user:).new(body:) }

  describe "#save" do
    specify do
      reply = form.save

      expect(reply).to be_persisted.and have_attributes(question:, user:, original_locale: nil)
      expect(reply.body.to_plain_text).to eq("War and Peace")
    end

    specify "analyzes the content later" do
      expect { form.save }.to have_enqueued_job(AnalyzeContentJob)
    end

    specify "subscribes the author to the reply" do
      expect { form.save }.to change(user.reply_subscriptions.active, :count).by(1)
    end

    specify "notifies the followers of the author" do
      follower = create(:user)
      follower.follows.create!(followee: user)

      expect { form.save }.to change(follower.notifications, :count).by(1)
        .and not_change(user.notifications, :count)
    end

    context "with a mention" do
      let_it_be(:bob) { create(:user) }

      let(:body) { "<p>Ask #{mention(bob)}</p>" }

      specify "notifies and subscribes the mentioned user" do
        expect { form.save }.to change(bob.notifications.where(type: "MentionNotifier::Notification"), :count).by(1)
          .and change(bob.reply_subscriptions.active, :count).by(1)
      end

      specify "notifies a mentioned follower once, about the mention" do
        bob.follows.create!(followee: user)

        expect { form.save }.to change(bob.notifications, :count).by(1)
        expect(bob.notifications.last.type).to eq("MentionNotifier::Notification")
      end
    end

    specify "shows the new replies banner to the other viewers of the question" do
      expect { form.save }.to have_broadcasted_turbo_stream_to(question, :live, action: :remove, target: "new_replies_marker")
    end

    context "without body" do
      let(:body) { "" }

      specify do
        expect { form.save }.to not_change(Reply, :count)
          .and not_have_broadcasted_to("#{question.to_gid_param}:live")
        expect(form.errors).to include(:body)
      end
    end
  end
end
