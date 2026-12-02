require "rails_helper"

describe User::UISettings do
  describe "#content_locale" do
    it "falls back to the UI locale" do
      expect(described_class.new(ui_locale: "ru").content_locale).to eq("ru")
      expect(described_class.new(ui_locale: "ru", content_locale: "de").content_locale).to eq("de")
    end
  end

  describe "#ui_locale" do
    it "falls back to the default when I18n no longer has the stored locale" do
      expect(described_class.new(ui_locale: "de").ui_locale).to eq("en")
    end
  end

  describe ".from_locale" do
    it "picks a supported UI locale" do
      expect(described_class.from_locale("ru-RU").ui_locale).to eq("ru")
      expect(described_class.from_locale("fr-FR").ui_locale).to eq("en")
    end

    it "picks the content locale and the first day of the week" do
      settings = described_class.from_locale("es-MX")

      expect(settings.content_locale).to eq("es")
      expect(settings.week_start).to eq(0)
    end

    it "falls back to the defaults" do
      settings = described_class.from_locale(nil)

      expect(settings.content_locale).to eq("en")
      expect(settings.week_start).to eq(1)
    end

    it "uses the UI locale for an unsupported content language" do
      settings = described_class.from_locale("ar-EG")

      expect(settings.content_locale).to eq("en")
      expect(settings.week_start).to eq(6)
    end
  end

  it "validates values" do
    user = build(:user, ui_settings: {content_locale: "xx", week_start: 5})

    expect(user).not_to be_valid
  end

  it "accepts an IANA time zone or none" do
    expect(build(:user, ui_settings: {time_zone: "Asia/Tokyo"})).to be_valid
    expect(build(:user, ui_settings: {time_zone: ""})).to be_valid
    expect(build(:user, ui_settings: {time_zone: "Mars/Olympus"})).not_to be_valid
  end
end
