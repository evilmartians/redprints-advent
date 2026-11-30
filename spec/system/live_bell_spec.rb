require "system_helper"

describe "Live bell" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:reply) { create(:reply, user:, body: "<p>War and Peace</p>") }
  let_it_be(:bob) { create(:user, name: "Bob") }

  before { sign_in_as(user) }

  specify "a new notification shows up and another tab syncs the read state" do
    visit root_path
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)

    perform_enqueued_jobs { deliver(:reaction, reactable: reply, user: bob) }

    within("#notifications_count") { expect(page).to have_text "1" }

    using_session(:other_tab) do
      sign_in_as(user)
      visit root_path
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    end

    click_on "Notifications"
    within("#notifications") { click_on "Bob reacted" }

    expect(page).to have_current_path(question_path(reply.question))

    using_session(:other_tab) do
      expect(page).to have_no_css("#notifications_count .count")
    end
  end

  specify "marking all as read in the dropdown updates this tab and the other one" do
    deliver(:reaction, reactable: reply, user: bob)

    using_session(:other_tab) do
      sign_in_as(user)
      visit root_path
      expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
      within("#notifications_count") { expect(page).to have_text "1" }
    end

    visit root_path
    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)

    click_on "Notifications"
    within("#notifications") { click_on "Mark all as read" }

    within("#notifications") { expect(page).to have_text "No new notifications yet" }
    expect(page).to have_no_css("#notifications_count .count")

    using_session(:other_tab) do
      expect(page).to have_no_css("#notifications_count .count")
    end
  end
end
