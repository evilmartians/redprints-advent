require "rails_helper"

describe Reaction do
  let_it_be(:reply) { create(:reply) }
  let_it_be(:user) { create(:user) }

  specify "ensures one reaction of a kind for each user" do
    create(:reaction, reactable: reply, user:, kind: "like")

    expect(build(:reaction, reactable: reply, user:, kind: "heart")).to be_valid
    expect(build(:reaction, reactable: reply, user:, kind: "like")).not_to be_valid
    expect { build(:reaction, reactable: reply, user:, kind: "like").save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
  end

  specify "prevents reactions to own posts" do
    reaction = build(:reaction, reactable: reply, user: reply.user)

    expect(reaction).not_to be_valid
    expect(reaction.errors[:base]).to eq(["You cannot react to your own post"])
  end

  specify "allows only known kinds" do
    expect(build(:reaction, reactable: reply, user:, kind: "ghost")).not_to be_valid
  end
end
