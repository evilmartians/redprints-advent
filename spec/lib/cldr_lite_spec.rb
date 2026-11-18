require "rails_helper"

describe CLDRLite do
  describe ".week_start_for" do
    it "uses the region of the tag" do
      expect(described_class.week_start_for("en-US")).to eq(0)
      expect(described_class.week_start_for("en-GB")).to eq(1)
      expect(described_class.week_start_for("ar-EG")).to eq(6)
      expect(described_class.week_start_for("zh-Hant-TW")).to eq(0)
    end

    it "uses the likely region of the language for a tag without a region" do
      expect(described_class.week_start_for("en")).to eq(0)
      expect(described_class.week_start_for("pt")).to eq(0)
      expect(described_class.week_start_for("ar")).to eq(6)
      expect(described_class.week_start_for("de")).to eq(1)
    end

    it "falls back to Monday" do
      expect(described_class.week_start_for(nil)).to eq(1)
      expect(described_class.week_start_for("xx")).to eq(1)
      expect(described_class.week_start_for("en-XX")).to eq(1)
      expect(described_class.week_start_for("dv-MV")).to eq(1)
    end
  end
end
