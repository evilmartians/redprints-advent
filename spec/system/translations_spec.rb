require "system_helper"

describe "Translations" do
  let_it_be(:user) { create(:user) }
  let_it_be(:question) { create(:question, title: "Show us your workplace") }
  let_it_be(:reply) { create(:reply, question:, body: "<p>Мой стол — кухонный, и вид отличный.</p>", original_locale: "ru") }

  before { sign_in_as(user) }

  specify "user translates a reply" do
    RubyLLM::Test.stub_response({source_locale: "ru", translations: [{locale: "en", name: "body", value: "<p>My desk is a kitchen table, and the view is great.</p>"}]})

    visit question_path(question)

    within "#reply_#{reply.id}" do
      click_on "Translate"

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

    expect(page).to have_text "The AI service is not available right now"
    within("#reply_#{reply.id}") { expect(page).to have_text "Мой стол" }
  end
end
