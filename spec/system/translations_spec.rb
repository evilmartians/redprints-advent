require "system_helper"

describe "Translations", :lightpanda do
  let_it_be(:user) { create(:user) }
  let_it_be(:question) { create(:question, title: "Show us your workplace") }
  let_it_be(:reply) { create(:reply, question:, body: "<p>Мой стол — кухонный, и вид отличный.</p>", original_locale: "ru") }

  before { sign_in_as(user) }

  specify "user translates a reply in the background" do
    RubyLLM::Test.stub_response({source_locale: "ru", translations: [{locale: "en", name: "body", value: "<p>My desk is a kitchen table, and the view is great.</p>"}]})

    visit question_path(question)

    within("#reply_#{reply.id}") { click_on "Translate" }
    within("#reply_#{reply.id}") { expect(page).to have_text "Translating…" }
    expect(page).to have_turbo_stream_connected(reply, user)

    perform_enqueued_jobs

    within "#reply_#{reply.id}" do
      expect(page).to have_text "My desk is a kitchen table, and the view is great."
      expect(page).to have_no_button "Translate"
      expect(page).to have_no_text "Мой стол"

      find("summary", text: "Show original").click

      expect(page).to have_text "Мой стол — кухонный, и вид отличный."
    end
  end

  specify "the AI service is not available" do
    allow(TranslatorAgent).to receive(:translate!).and_raise(RubyLLM::ServiceUnavailableError.new("Overloaded"))

    visit question_path(question)

    within("#reply_#{reply.id}") { click_on "Translate" }
    within("#reply_#{reply.id}") { expect(page).to have_text "Translating…" }
    expect(page).to have_turbo_stream_connected(reply, user)

    perform_enqueued_jobs

    within "#reply_#{reply.id}" do
      expect(page).to have_text "The AI service is not available right now"
      expect(page).to have_text "Мой стол"
      expect(page).to have_button "Translate"
    end
  end

  context "with a translation" do
    before { reply.update!(translations: [{locale: "en", fields: {body: "<p>My desk is a kitchen table.</p>"}}]) }

    specify "user shows it with a click" do
      visit question_path(question)

      within "#reply_#{reply.id}" do
        expect(page).to have_text "Мой стол"

        click_on "Translate"

        expect(page).to have_text "My desk is a kitchen table."
      end
    end

    specify "user sees it right away with automatic translations" do
      user.update!(ui_settings: {auto_translate_content: true})

      visit question_path(question)

      within "#reply_#{reply.id}" do
        expect(page).to have_text "My desk is a kitchen table."
        expect(page).to have_css("summary", text: "Show original")
      end
    end
  end

  specify "the Translate button shows when the language is unknown or another one, and not on own answers" do
    same = create(:reply, question:, body: "<p>My desk is by the window.</p>", original_locale: "en")
    unknown = create(:reply, question:, body: "<p>Mein Schreibtisch</p>")
    own = create(:reply, question:, user:, body: "<p>Mein Tisch</p>")

    visit question_path(question)

    within("#reply_#{same.id}") { expect(page).to have_no_button "Translate" }
    within("#reply_#{unknown.id}") { expect(page).to have_button "Translate" }
    within("#reply_#{reply.id}") { expect(page).to have_button "Translate" }
    within("#reply_#{own.id}") { expect(page).to have_no_button "Translate" }
  end
end
