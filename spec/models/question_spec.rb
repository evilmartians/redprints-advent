require "rails_helper"

describe Question do
  describe "#publish_date" do
    specify "ensures uniqueness" do
      create(:question, publish_day: "12")

      expect { create(:question, publish_day: "12") }.to raise_error(ActiveRecord::RecordInvalid)

      unsaved_question = build(:question, publish_day: "12")

      expect { unsaved_question.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end

    specify "requires december" do
      question = build_stubbed(:question, publish_date: "2024-11-20")
      expect(question).not_to be_valid
      expect(question.errors[:publish_date]).to include("must be published in December")
    end
  end
end
