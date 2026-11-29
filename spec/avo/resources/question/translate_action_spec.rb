require "rails_helper"

describe Avo::Resources::Question::TranslateAction do
  subject(:action) { described_class.new }

  let_it_be(:question) { create(:question, title: "Libro del año", body: "<p>¿Qué libro recomiendas?</p>") }

  describe "#handle" do
    subject { action.handle(query: [question]) }

    it "translates into all the content languages and corrects the original language" do
      RubyLLM::Test.stub_response({
        source_locale: "es",
        translations: [
          {locale: "en", name: "title", value: "Book of the year"}, {locale: "en", name: "body", value: "<p>Which book do you recommend?</p>"},
          {locale: "de", name: "title", value: "Buch des Jahres"}, {locale: "de", name: "body", value: "<p>Welches Buch empfiehlst du?</p>"}
        ]
      })

      subject

      expect(question.reload.original_locale).to eq("es")
      expect(question.localized_title("en")).to eq("Book of the year")
      expect(question.localized_rich_body("de").to_html).to eq("<p>Welches Buch empfiehlst du?</p>")
      expect(RubyLLM::Test.last_request.messages.last.content).to include(%("target_locales":#{AppConfig.content_locales.to_json}))
      expect(action.response[:messages]).to include(hash_including(type: :success))
    end

    context "when the LLM fails" do
      before { allow(TranslatorAgent).to receive(:translate!).and_raise(RubyLLM::ServiceUnavailableError.new("Unavailable")) }

      it "reports an error" do
        subject

        expect(question.reload.translations).to be_empty
        expect(action.response[:messages]).to include(hash_including(type: :error))
      end
    end
  end
end
