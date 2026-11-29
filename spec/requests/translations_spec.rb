require "rails_helper"

describe "/translation" do
  let_it_be(:question) { create(:question) }
  let_it_be(:reply, reload: true) { create(:reply, question:, body: "<p>I met 14 Martians this year!</p>") }
  let_it_be(:comment, reload: true) { create(:comment, reply:, body: "<p>А я только себя в зеркале видел</p>", original_locale: "en") }

  let(:user) { create(:user, ui_settings: {content_locale: "es"}) }

  describe "POST /replies/:reply_id/translation" do
    let(:request) { post reply_translation_path(reply), as: :turbo_stream }

    specify do
      RubyLLM::Test.stub_response({source_locale: "en", translations: [{locale: "es", name: "body", value: "<p>¡Conocí a 14 marcianos este año!</p>"}]})

      is_expected.to have_http_status(:ok)
      expect(reply.reload.localized_rich_body("es").to_html).to eq("<p>¡Conocí a 14 marcianos este año!</p>")
      expect(RubyLLM::Test.requests.size).to eq(1)
    end

    specify "already translated" do
      reply.update!(translations: [{locale: "es", fields: {body: "<p>Hola</p>"}}])

      is_expected.to have_http_status(:ok)
      expect(RubyLLM::Test.requests).to be_empty
    end

    specify "in the user's language" do
      reply.update!(original_locale: "es")

      is_expected.to have_http_status(:ok)
      expect(RubyLLM::Test.requests).to be_empty
    end

    specify "LLM error" do
      allow(TranslatorAgent).to receive(:translate!).and_raise(RubyLLM::RateLimitError.new("Rate limit"))

      is_expected.to have_http_status(:service_unavailable)
    end

    context "when the question is not active" do
      before { question.update!(active: false) }

      specify do
        is_expected.to have_http_status(:not_found)
      end
    end
  end

  describe "POST /comments/:comment_id/translation" do
    let(:request) { post comment_translation_path(comment), as: :turbo_stream }

    specify "corrects the original locale" do
      RubyLLM::Test.stub_response({source_locale: "ru", translations: [{locale: "es", name: "body", value: "<p>Y yo solo me vi en el espejo</p>"}]})

      is_expected.to have_http_status(:ok)
      expect(comment.reload).to have_attributes(original_locale: "ru")
      expect(comment.translations.map(&:locale)).to eq(%w[es])
    end
  end
end
