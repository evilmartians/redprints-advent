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

    it "defines only the plain reader for a plain attribute" do
      expect(record).to respond_to(:localized_body)
      expect(record).not_to respond_to(:localized_rich_body)
    end

    context "with rich text" do
      with_model :RichMoco do
        table do |t|
          t.string :original_locale
          t.json :translations, default: []
          t.timestamps null: false
        end

        model do
          include Localizable

          has_rich_text :body
          translates :body
        end
      end

      let(:rich_record) do
        RichMoco.create!(body: "<p>This is <strong>test</strong></p>", translations: [{locale: "ru", fields: {body: "<p>Это <strong>тест</strong></p>"}}])
      end

      describe "#localized_rich_text" do
        it "returns the translation as rich text content" do
          expect(rich_record.localized_rich_text(:body, :ru)).to be_a(ActionText::Content)
          expect(rich_record.localized_rich_text(:body, :ru).to_html).to eq("<p>Это <strong>тест</strong></p>")
        end

        it "returns the original rich text if no translation" do
          expect(rich_record.localized_rich_text(:body, :es)).to eq(rich_record.body)
        end

        it "defines only the rich text reader for a rich text attribute" do
          expect(rich_record.localized_rich_body(:ru).to_html).to eq("<p>Это <strong>тест</strong></p>")
          expect(rich_record).not_to respond_to(:localized_body)
        end
      end
    end
  end
end
