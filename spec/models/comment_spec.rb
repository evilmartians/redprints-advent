require "rails_helper"

describe Comment do
  let_it_be(:reply) { create(:reply) }

  specify "reply counter_cache" do
    expect { create(:comment, reply:) }.to change { reply.reload.comments_count }.by(1)
  end
end
