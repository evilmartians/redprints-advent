require "rails_helper"

describe Question::WithUserQuery do
  let_it_be(:user) { create(:user) }

  let_it_be(:question_1) { create(:question) }
  let_it_be(:question_2) { create(:question) }

  let_it_be(:reply_1) { create(:reply, question: question_1, created_at: 1.day.ago) }
  let_it_be(:reply_2) { create(:reply, question: question_2, created_at: 2.days.ago, user:) }

  let(:scope) { Question.where(id: [question_1.id, question_2.id]).order(id: :asc) }

  subject { scope.with_user_info(user) }

  specify do
    is_expected.to eq([question_1, question_2])
  end

  specify "#answered" do
    expect(subject.map(&:answered)).to eq([false, true])
  end

  describe "#seen" do
    before_all { question_2.visit!(user) }

    specify do
      expect(subject.map(&:seen)).to eq([false, true])
    end

    context "when new reply is added" do
      let!(:new_reply) { create(:reply, question: question_2) }

      specify do
        expect(subject.map(&:seen)).to eq([false, false])
      end

      specify "new reply is deleted" do
        new_reply.destroy!

        expect(subject.map(&:seen)).to eq([false, true])
      end
    end
  end
end
