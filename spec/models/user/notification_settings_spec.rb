require "rails_helper"

describe User::NotificationSettings do
  describe ".bits_from_hash" do
    specify do
      expect(described_class.bits_from_hash({})).to eq(0)
      expect(described_class.bits_from_hash({"no_questions" => "1", "no_reactions" => "0"})).to eq(described_class::NO_QUESTIONS)
      expect(described_class.bits_from_hash({"no_questions" => true, "no_reactions" => true})).to eq(described_class::NO_QUESTIONS | described_class::NO_REACTIONS)
      expect(described_class.bits_from_hash({"comment_emails" => "1"})).to eq(described_class::COMMENT_EMAILS)
    end
  end

  describe "#no_questions?" do
    specify do
      expect(described_class.new(0)).not_to be_no_questions
      expect(described_class.new(described_class::NO_QUESTIONS)).to be_no_questions
      expect(described_class.new(described_class::NO_REACTIONS)).not_to be_no_questions
    end
  end

  describe "#no_reactions?" do
    specify do
      expect(described_class.new(0)).not_to be_no_reactions
      expect(described_class.new(described_class::NO_REACTIONS)).to be_no_reactions
      expect(described_class.new(described_class::NO_QUESTIONS)).not_to be_no_reactions
    end
  end

  describe "#no_digest?" do
    specify do
      expect(described_class.new(0)).not_to be_no_digest
      expect(described_class.new(described_class::NO_DIGEST)).to be_no_digest
      expect(described_class.new(described_class::NO_REACTIONS)).not_to be_no_digest
    end
  end

  describe "#comment_emails?" do
    specify do
      expect(described_class.new(0)).not_to be_comment_emails
      expect(described_class.new(described_class::COMMENT_EMAILS)).to be_comment_emails
      expect(described_class.new(described_class::NO_DIGEST)).not_to be_comment_emails
    end
  end
end
