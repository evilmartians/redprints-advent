require "rails_helper"

describe Reply::MissedFromFolloweesQuery do
  let_it_be(:user) { create(:user) }
  let_it_be(:bob) { create(:user) }
  let_it_be(:question) { create(:question) }

  before_all { user.follows.create!(followee: bob) }

  let(:since) { 2.days.ago }

  subject(:replies) { Reply.missed_from_followees(user, since:) }

  specify "new answers from people the user follows" do
    reply = create(:reply, question:, user: bob)
    create(:reply, question:)

    expect(replies).to eq([reply])
  end

  specify "not seen after the answer" do
    reply = travel_to(1.day.ago) { create(:reply, question:, user: bob) }
    travel_to(2.days.ago) { question.visit!(user) }

    expect(replies).to eq([reply])

    question.visit!(user)

    expect(Reply.missed_from_followees(user, since:)).to be_empty
  end

  specify "only since the given time" do
    travel_to(3.days.ago) { create(:reply, question:, user: bob) }

    expect(replies).to be_empty
  end

  specify "only to active questions" do
    create(:reply, question: create(:question, active: false), user: bob)

    expect(replies).to be_empty
  end
end
