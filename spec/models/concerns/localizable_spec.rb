require "rails_helper"

describe Localizable do
  with_model :LocoMoco do
    table do |t|
      t.string :body
      t.string :name
      t.string :original_locale
      t.json :translations, default: []
      t.timestamps null: false
    end

    model do
      include Localizable

      translates :body
    end
  end

  let!(:record) do
    LocoMoco.create!(
      body: "This is test", name: "Foo", translations: [{locale: "ru", fields: {body: "Это тест"}}]
    ).reload # ensure it's reloaded to clear the dirty tracking
  end

  describe "#original_locale" do
    it "uses the default content locale" do
      expect(record.original_locale).to eq("en")
    end
  end

  describe "#translated_into?" do
    it "returns true for the original locale and existing translations" do
      expect(record.translated_into?("en")).to be(true)
      expect(record.translated_into?(:ru)).to be(true)
      expect(record.translated_into?(:es)).to be(false)
    end
  end

  describe "#localized" do
    it "returns translated content" do
      expect(record.localized(:body, :ru)).to eq("Это тест")
      expect(record.localized_body(:ru)).to eq("Это тест")
    end

    it "returns original content if no translation" do
      expect(record.localized(:body, :es)).to eq("This is test")
      expect(record.localized(:body, :en)).to eq("This is test")
    end

    it "uses the current content locale (not the UI locale) by default" do
      expect(record.localized_body).to eq("This is test")

      Current.set(content_locale: "ru") do
        I18n.with_locale(:en) do
          expect(record.localized_body).to eq("Это тест")
        end
      end
    end
  end
end
