require "rails_helper"

describe User::NotificationFeed do
  let_it_be(:user) { create(:user) }
  let_it_be(:reply) { create(:reply, user:) }
  let_it_be(:comment) { create(:comment, user:) }

  let(:feed) { described_class.new(user) }

  before_all do
    travel_to(3.hours.ago) { ReactionNotifier.with(record: create(:reaction, reactable: reply)).deliver }
    travel_to(2.hours.ago) { ReactionNotifier.with(record: create(:reaction, reactable: comment)).deliver }
    travel_to(1.hour.ago) { ReactionNotifier.with(record: create(:reaction, reactable: reply, kind: "heart")).deliver }
  end

  describe "#groups" do
    specify "groups the reactions to the same reply or comment, newest first" do
      groups = feed.groups

      expect(groups.map { it.map { it.record.reactable } }).to eq([[reply, reply], [comment]])
    end

    specify "only unread" do
      user.notifications.first.mark_as_read!

      expect(feed.groups.flatten.size).to eq(2)
    end
  end

  describe "#count" do
    specify do
      expect(feed.count).to eq(2)
    end
  end

  describe "#mark_as_read" do
    specify "marks the whole group" do
      notification = feed.groups.first.first

      expect { feed.mark_as_read(notification) }.to change { user.notifications.unread.count }.from(3).to(1)
    end
  end

  describe "#mark_all_as_read" do
    specify do
      expect { feed.mark_all_as_read }.to change { user.notifications.unread.count }.from(3).to(0)
    end
  end
end
