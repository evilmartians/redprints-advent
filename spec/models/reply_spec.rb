require "rails_helper"

describe Reply do
  let_it_be(:question) { create(:question) }

  specify "question counter_cache" do
    expect { create(:reply, question:) }.to change { question.reload.replies_count }.by(1)
  end

  specify "ensures user uniqueness" do
    user = create(:user)

    create(:reply, question:, user:)

    expect { create(:reply, question:, user:) }.to raise_error(ActiveRecord::RecordInvalid)
    expect { build(:reply, question:, user:).save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)

    another_question = create(:question)

    expect(build(:reply, question: another_question, user:)).to be_valid
  end
end
