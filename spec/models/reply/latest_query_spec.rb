require "rails_helper"

describe Reply::LatestQuery do
  let_it_be(:question_1) { create(:question) }
  let_it_be(:question_2) { create(:question) }

  let_it_be(:replies_1) { Array.new(4) { |i| create(:reply, question: question_1, created_at: (4 - i).hours.ago) } }
  let_it_be(:replies_2) { Array.new(2) { |i| create(:reply, question: question_2, created_at: (2 - i).hours.ago) } }

  specify do
    expect(Reply.latest(3)).to eq([replies_2.last, replies_1.last, replies_2.first, replies_1[2], replies_1[1]])
  end

  specify "per question, also when preloaded" do
    questions = Question.where(id: [question_1, question_2]).order(:id).includes(:latest_replies)

    expect(questions.map { it.latest_replies.to_a }).to eq([replies_1.last(3).reverse, replies_2.reverse])
  end
end
