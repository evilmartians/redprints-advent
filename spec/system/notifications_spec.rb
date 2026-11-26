require "system_helper"

describe "Notifications" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:reply) { create(:reply, question:, user:, body: "<p>War and Peace</p>") }

  before { sign_in_as(user) }

  specify "user opens a reaction notification" do
    bob = create(:user, name: "Bob")
    ReactionNotifier.with(record: create(:reaction, reactable: reply, user: bob, kind: "heart")).deliver

    visit root_path

    click_on "Notifications"

    within "#notifications" do
      expect(page).to have_text "Bob reacted"
      expect(page).to have_text "Book of the year"

      click_on "Bob reacted"
    end

    expect(page).to have_current_path(question_path(question))
    expect(page).to have_text "War and Peace"

    click_on "Notifications"

    within("#notifications") { expect(page).to have_text "No new notifications yet" }
  end
end
