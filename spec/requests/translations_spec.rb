require "rails_helper"

describe "/translation" do
  let_it_be(:question) { create(:question) }
  let_it_be(:reply, reload: true) { create(:reply, question:, body: "<p>I met 14 Martians this year!</p>") }
  let_it_be(:comment, reload: true) { create(:comment, reply:, body: "<p>А я только себя в зеркале видел</p>", original_locale: "en") }

  let(:user) { create(:user, ui_settings: {content_locale: "es"}) }

  describe "POST /replies/:reply_id/translation" do
    let(:request) { post reply_translation_path(reply), as: :turbo_stream }

    specify "translates in the background" do
      expect { request }.to have_enqueued_job(TranslationJob).with(reply, "es", user)
      is_expected.to have_http_status(:ok)
      expect(RubyLLM::Test.requests).to be_empty
    end

    specify "already translated" do
      reply.update!(original_locale: "en", translations: [{locale: "es", fields: {body: "<p>Hola</p>"}}])

      expect { request }.not_to have_enqueued_job(TranslationJob)
      is_expected.to have_http_status(:ok)
    end

    specify "in the user's language" do
      reply.update!(original_locale: "es")

      expect { request }.not_to have_enqueued_job(TranslationJob)
      is_expected.to have_http_status(:ok)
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

    specify do
      expect { request }.to have_enqueued_job(TranslationJob).with(comment, "es", user)
    end
  end
end
