require "system_helper"

describe "Notifications" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:reply) { create(:reply, question:, user:, body: "<p>War and Peace</p>") }

  before { sign_in_as(user) }

  specify "user opens a reaction notification" do
    bob = create(:user, name: "Bob")
    deliver(:reaction, reactable: reply, user: bob, kind: "heart")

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

  specify "user subscribes to a reply and gets notified about comments" do
    bob = create(:user, name: "Bob")
    other_reply = create(:reply, question:, user: bob, body: "<p>Anna Karenina</p>")

    visit question_path(question)

    within "#reply_#{other_reply.id}" do
      click_on "Subscribe"

      expect(page).to have_button "Subscribed"
    end

    deliver(:comment, reply: other_reply, user: create(:user, name: "Carol"), body: "<p>A classic</p>")

    visit root_path

    click_on "Notifications"

    within "#notifications" do
      expect(page).to have_text "Carol commented on Bob’s reply"
      expect(page).to have_text "A classic"

      click_on "Carol commented"
    end

    expect(page).to have_current_path(question_path(question))
  end

  specify "user follows a person and gets notified about their answers" do
    bob = create(:user, name: "Bob", nickname: "bob")

    visit person_path("bob")

    click_on "Follow"

    expect(page).to have_button "Following"

    new_question = create(:question, title: "Song of the year")
    deliver(:reply, question: new_question, user: bob, body: "<p>Bohemian Rhapsody</p>")

    visit root_path

    click_on "Notifications"

    within "#notifications" do
      expect(page).to have_text "Bob answered"
      expect(page).to have_text "Song of the year"

      click_on "Bob answered"
    end

    expect(page).to have_current_path(question_path(new_question))
    expect(page).to have_text "Bohemian Rhapsody"

    visit edit_profile_path

    click_on "Following"

    expect(page).to have_current_path(edit_profile_path)
    expect(page).to have_text "You do not follow anyone yet"
  end
end
