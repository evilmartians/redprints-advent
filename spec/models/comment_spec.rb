require "rails_helper"

describe Comment do
  let_it_be(:reply) { create(:reply) }

  specify "reply counter_cache" do
    expect { create(:comment, reply:) }.to change { reply.reload.comments_count }.by(1)
  end

  describe "#destroy" do
    it "deletes the notifications about its reactions" do
      comment = create(:comment, reply:)
      deliver(:reaction, reactable: comment)

      expect { comment.destroy! }.to change(Noticed::Notification, :count).to(0)
    end
  end
end
