require "rails_helper"

describe TranslatorAgent do
  describe ".translate" do
    let_it_be(:reply, reload: true) { create(:reply, body: "<p>Группа крови на рукаве</p>", original_locale: "en", translations: [{locale: "de", fields: {body: "<p>Alt</p>"}}]) }

    specify "translates the record, corrects its original locale, and saves it" do
      RubyLLM::Test.stub_response({
        source_locale: "ru",
        translations: [{locale: "en", name: "body", value: "<p>Blood type on the sleeve</p>"}]
      })

      described_class.translate!(reply, to: %w[en])

      reply.reload
      expect(reply.original_locale).to eq("ru")
      expect(reply.localized_rich_body("en").body.to_html).to eq("<p>Blood type on the sleeve</p>")

      request = RubyLLM::Test.last_request
      expect(request.model.id).to eq(LLMConfig.translation_model)
      expect(request.messages.first.content).to include("Identify the language of the post", "- ja (日本語)")
      expect(request.messages.last.content).to include("Группа крови на рукаве", %("target_locales":["en"]))
    end

    specify "adds the translations to the existing ones" do
      RubyLLM::Test.stub_response({
        source_locale: "ru",
        translations: [{locale: "es", name: "body", value: "<p>Grupo sanguíneo en la manga</p>"}]
      })

      described_class.translate!(reply, to: %w[es])

      expect(reply.reload.translations.map(&:locale)).to contain_exactly("de", "es")
      expect(reply.localized_rich_body("de").body.to_html).to eq("<p>Alt</p>")
    end

    specify "keeps the original locale when the language is not supported" do
      RubyLLM::Test.stub_response({source_locale: "other", translations: []})

      described_class.translate!(reply, to: %w[es])

      expect(reply.reload.original_locale).to eq("en")
    end

    specify "an unexpected answer" do
      RubyLLM::Test.stub_response("Sorry, I cannot help with that.")

      expect { described_class.translate!(reply, to: %w[en]) }.to raise_error(RubyLLM::Error, "Unexpected translation response")
    end
  end

  describe ".detect!" do
    let_it_be(:reply, reload: true) { create(:reply, body: "<p>Группа крови на рукаве</p>") }

    specify "sets the original locale" do
      RubyLLM::Test.stub_response({locale: "ru"})

      described_class.detect!(reply)

      expect(reply.reload.original_locale).to eq("ru")
      expect(reply.translations).to be_empty

      request = RubyLLM::Test.last_request
      expect(request.messages.first.content).to include("You identify the language", "- ja (日本語)")
      expect(request.messages.first.content).not_to include("translator")
      expect(request.messages.last.content).to include("Группа крови на рукаве")
    end

    specify "keeps the original locale empty when the language is not supported" do
      RubyLLM::Test.stub_response({locale: "other"})

      described_class.detect!(reply)

      expect(reply.reload.original_locale).to be_nil
    end

    specify "an unexpected answer" do
      RubyLLM::Test.stub_response("Sorry, I cannot help with that.")

      expect { described_class.detect!(reply) }.to raise_error(RubyLLM::Error, "Unexpected detection response")
    end
  end
end
