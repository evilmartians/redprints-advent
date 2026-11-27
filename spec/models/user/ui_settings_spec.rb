require "rails_helper"

describe User::UISettings do
  it "defaults to the first content locale" do
    AppConfig.with(content_locales: %w[de fr]) do
      expect(described_class.new.content_locale).to eq("de")
    end
  end

  describe "#ui_locale" do
    it "falls back to the default when the config no longer has the stored locale" do
      expect(described_class.new(ui_locale: "de").ui_locale).to eq("en")
    end
  end

  describe ".from_locale" do
    it "picks a supported UI locale" do
      AppConfig.with(ui_locales: %w[en de]) do
        expect(described_class.from_locale("de-AT").ui_locale).to eq("de")
        expect(described_class.from_locale("fr-FR").ui_locale).to eq("en")
      end
    end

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
