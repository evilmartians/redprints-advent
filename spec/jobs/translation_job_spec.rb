require "rails_helper"

describe TranslationJob do
  let_it_be(:user) { create(:user, ui_settings: {content_locale: "es"}) }
  let_it_be(:reply, reload: true) { create(:reply, body: "<p>I met 14 Martians this year!</p>") }

  describe "#perform" do
    let(:perform) { described_class.perform_now(reply, "es", user) }

    specify "translates and sends the translation to the user" do
      RubyLLM::Test.stub_response({source_locale: "en", translations: [{locale: "es", name: "body", value: "<p>¡Conocí a 14 marcianos este año!</p>"}]})

      expect { perform }.to have_broadcasted_turbo_stream_to(reply, user, action: :update, target: "content_reply_#{reply.id}")
      expect(reply.reload).to have_attributes(original_locale: "en")
      expect(reply.localized_rich_body("es").body.to_html).to eq("<p>¡Conocí a 14 marcianos este año!</p>")
    end

    specify "corrects the original locale" do
      RubyLLM::Test.stub_response({source_locale: "ru", translations: [{locale: "es", name: "body", value: "<p>Hola</p>"}]})

      perform

      expect(reply.reload.original_locale).to eq("ru")
    end

    specify "LLM error" do
      allow(TranslatorAgent).to receive(:translate!).and_raise(RubyLLM::RateLimitError.new("Rate limit"))

      expect { perform }.to have_broadcasted_turbo_stream_to(reply, user, action: :update, target: "content_reply_#{reply.id}")
      expect(reply.reload.translations).to be_empty
    end
  end
end
