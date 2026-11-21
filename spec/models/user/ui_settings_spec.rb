require "rails_helper"

describe User::UISettings do
  it "defaults to the first content locale" do
    AppConfig.with(content_locales: %w[de fr]) do
      expect(described_class.new.content_locale).to eq("de")
    end
  end

  describe ".from_locale" do
    it "picks the content locale and the first day of the week" do
      settings = described_class.from_locale("es-MX")

      expect(settings.content_locale).to eq("es")
      expect(settings.week_start).to eq(0)
    end

    it "falls back to the defaults" do
      settings = described_class.from_locale(nil)

      expect(settings.content_locale).to eq(AppConfig.default_content_locale)
      expect(settings.week_start).to eq(1)
    end

    it "uses the default content locale for an unsupported language" do
      settings = described_class.from_locale("ar-EG")

      expect(settings.content_locale).to eq(AppConfig.default_content_locale)
      expect(settings.week_start).to eq(6)
    end
  end

  it "validates values" do
    user = build(:user, ui_settings: {content_locale: "xx", week_start: 5})

    expect(user).not_to be_valid
  end
end
