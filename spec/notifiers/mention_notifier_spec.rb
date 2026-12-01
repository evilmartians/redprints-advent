require "rails_helper"

describe MentionNotifier do
  let_it_be(:author) { create(:user) }
  let_it_be(:bob) { create(:user) }
  let_it_be(:carol) { create(:user) }

  let(:reply) { create(:reply, user: author, body: "<p>Hi #{mention(bob)} and #{mention(author)}</p>") }

  let(:notify) { described_class.with(record: reply).deliver }

  describe "recipients" do
    specify "notifies the mentioned users, not the author" do
      expect { notify }.to change(bob.notifications, :count).by(1)
        .and not_change(author.notifications, :count)
      expect(bob.notifications.last.event).to have_attributes(record: reply)
    end

    specify "notifies only the new mentionees after an edit" do
      described_class.with(record: reply).deliver
      reply.update!(body: "<p>Hi #{mention(bob)} and #{mention(carol)}</p>")

      expect { notify }.to change(carol.notifications, :count).by(1)
        .and not_change(bob.notifications, :count)
    end

    specify "without mentions" do
      reply.update!(body: "<p>Hi all</p>")

      expect { notify }.not_to change(Noticed::Notification, :count)
    end
  end
end
