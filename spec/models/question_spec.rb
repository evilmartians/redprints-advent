require "rails_helper"

describe Question do
  describe ".december" do
    let(:year) { AppConfig.advent_year }

    specify do
      _q0 = build(:question, publish_date: "#{year}-11-30").tap { it.save!(validate: false) }
      q1 = create(:question, publish_date: "#{year}-12-01")
      q2 = create(:question, publish_date: "#{year}-12-12")
      q3 = create(:question, publish_date: "#{year}-12-31")
      _q4 = build(:question, publish_date: "#{year.to_i + 1}-01-01").tap { it.save!(validate: false) }
      _qn = build(:question, publish_date: "#{year.to_i + 1}-12-23").tap { it.save!(validate: false) }

      expect(Question.december).to match_array([q1, q2, q3])
    end

    context "with a 24-day advent" do
      around { |ex| AppConfig.with(advent_days: 24, &ex) }

      specify do
        q1 = create(:question, publish_date: "#{year}-12-24")
        _q2 = build(:question, publish_date: "#{year}-12-25").tap { it.save!(validate: false) }

        expect(Question.december).to match_array([q1])
      end
    end
  end

  describe ".unvisited_by" do
    let_it_be(:user) { create(:user) }

    around { |ex| travel_to(Time.zone.local(AppConfig.advent_year, 12, 10, 9), &ex) }

    specify "active questions opened after the day of `since` and not visited" do
      fresh = create(:question, publish_day: 9)
      create(:question, publish_day: 8)
      create(:question, publish_day: 10, active: false)
      create(:question, publish_day: 11).visit!(user)

      expect(described_class.unvisited_by(user, since: 2.days.ago)).to eq([fresh])
    end
  end

  describe "#publish_date" do
    specify "ensures uniqueness" do
      create(:question, publish_day: "12")

      expect { create(:question, publish_day: "12") }.to raise_error(ActiveRecord::RecordInvalid)

      unsaved_question = build(:question, publish_day: "12")

      expect { unsaved_question.save!(validate: false) }.to raise_error(ActiveRecord::RecordNotUnique)
    end

    specify "requires the advent year" do
      question = build_stubbed(:question, publish_date: "#{AppConfig.advent_year - 1}-12-20")
      expect(question).not_to be_valid
      expect(question.errors[:publish_date]).to include("must be published in #{AppConfig.advent_year}")
    end

    specify "requires december" do
      question = build_stubbed(:question, publish_date: "#{AppConfig.advent_year}-11-20")
      expect(question).not_to be_valid
      expect(question.errors[:publish_date]).to include("must be published in December")
    end

    context "with a 24-day advent" do
      around { |ex| AppConfig.with(advent_days: 24, &ex) }

      specify "requires an advent day" do
        question = build_stubbed(:question, publish_date: "#{AppConfig.advent_year}-12-25")
        expect(question).not_to be_valid
        expect(question.errors[:publish_date]).to include("must be published from December 1 to December 24")
      end
    end
  end

  describe "#visit!" do
    let_it_be(:user) { create(:user) }
    let_it_be(:question) { create(:question) }

    it "creates a visit once and then updates it" do
      expect { question.visit!(user) }.to change(question.user_visits, :count).by(1)

      travel 1.minute

      expect { question.visit!(user) }.to not_change(question.user_visits, :count)
        .and change { question.user_visits.find_by(user:).updated_at }
    end
  end
end
