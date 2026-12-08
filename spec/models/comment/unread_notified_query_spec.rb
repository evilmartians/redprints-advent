require "rails_helper"

describe Comment::UnreadNotifiedQuery do
  let_it_be(:reply) { create(:reply) }
  let_it_be(:bob) { create(:user) }
  let_it_be(:carol) { create(:user) }

  before_all { reply.subscribe(bob, carol) }

  let(:window) { Time.zone.local(AppConfig.advent_year, 12, 10, 12, 5)...Time.zone.local(AppConfig.advent_year, 12, 10, 12, 10) }

  subject(:comments) { described_class.resolve(notifier: CommentNotifier, created_at: window).map { [it.recipient_id, it.id] } }

  specify "comment notifications created in the window" do
    comment = travel_to(window.begin) { deliver(:comment, reply:).record }
    travel_to(window.end) { deliver(:comment, reply:) }

    expect(comments).to contain_exactly([bob.id, comment.id], [carol.id, comment.id])
  end

  specify "skips read notifications" do
    comment = travel_to(window.begin) { deliver(:comment, reply:).record }
    bob.notifications.mark_as_read

    expect(comments).to eq([[carol.id, comment.id]])
  end

  specify "skips mentions" do
    travel_to(window.begin) { deliver(:comment, reply:, via: MentionNotifier, body: "<p>Hi #{mention(bob)}</p>") }

    expect(bob.notifications.count).to eq(1)
    expect(comments).to be_empty
  end
end
