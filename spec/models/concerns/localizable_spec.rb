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
      body: "This is test", name: "Foo", original_locale: "en", translations: [{locale: "ru", fields: {body: "Это тест"}}]
    ).reload # ensure it's reloaded to clear the dirty tracking
  end

  describe "#original_locale" do
    it "is empty until the language is known" do
      expect(LocoMoco.new.original_locale).to be_nil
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
          expect(rich_record.localized_rich_text(:body, :es)).to eq(rich_record.body.body)
        end

        it "defines only the rich text reader for a rich text attribute" do
          expect(rich_record.localized_rich_body(:ru).to_html).to eq("<p>Это <strong>тест</strong></p>")
          expect(rich_record).not_to respond_to(:localized_body)
        end
      end

      describe "#translatable_fields" do
        it "returns the HTML of a rich text field" do
          expect(rich_record.translatable_fields).to eq([{name: "body", value: "<p>This is <strong>test</strong></p>"}])
        end
      end

      describe "an update of a translatable field" do
        it "drops the translations of a rich text field" do
          rich_record.update!(body: "<p>New text</p>")

          expect(rich_record.reload.translations).to be_empty
        end
      end
    end
  end

  describe "#translatable_fields" do
    it "returns the plain fields" do
      expect(record.translatable_fields).to eq([{name: "body", value: "This is test"}])
    end
  end

  describe "#add_translated_field" do
    it "adds a field to the translation into the locale" do
      record.add_translated_field("body", "Das ist ein Test", "de")
      record.add_translated_field("body", "Это проверка", "ru")
      record.save!

      expect(record.reload.localized_body("de")).to eq("Das ist ein Test")
      expect(record.localized_body("ru")).to eq("Это проверка")
    end
  end

  describe "an update of a translatable field" do
    it "drops the translations" do
      record.update!(body: "New text")

      expect(record.reload.translations).to be_empty
    end

    it "keeps the translations when they change too" do
      record.update!(body: "New text", translations: [{locale: "ru", fields: {body: "Новый текст"}}])

      expect(record.reload.translations.map(&:locale)).to eq(%w[ru])
    end

    it "keeps the translations when another field changes" do
      record.update!(name: "Bar")

      expect(record.reload.translations.map(&:locale)).to eq(%w[ru])
    end
  end
end
