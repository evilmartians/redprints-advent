require "system_helper"

describe "People", :lightpanda do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Show us your workplace", publish_day: 4) }
  let_it_be(:bob) { create(:user, name: "Bob Cat", nickname: "bob") }
  let_it_be(:reply) { create(:reply, question:, user: bob, body: "<p>My desk this morning:</p>#{embed_fixture("images/pixel.jpeg")}") }

  before { sign_in_as(user) }

  specify "user opens the profile of an author" do
    visit question_path(question)

    within("#reply_#{reply.id}") { click_on "Bob Cat" }

    expect(page).to have_current_path("/people/@bob")
    expect(page).to have_css("h1", text: "Bob Cat")
    expect(page).to have_text "@bob"
    expect(page).to have_text "Day 4 · Show us your workplace"
    expect(page).to have_text "My desk this morning:"
    expect(page).to have_css("img")

    click_on "Show us your workplace"

    expect(page).to have_current_path(question_path(question))
  end
end
