require "system_helper"

describe "Publication", :lightpanda do
  let_it_be(:user) { create(:user) }
  let_it_be(:question) do
    create(:question, :with_cover, title: "Book of the year", publish_date: Date.new(AppConfig.advent_year, 12, 2), active: false,
      created_at: Time.zone.local(AppConfig.advent_year, 11, 30))
  end

  before { sign_in_as(user) }

  specify "a question opens on its day" do
    travel_to Time.zone.local(AppConfig.advent_year, 12, 1, 23, 30)

    visit root_path

    expect(page).to have_text "December #{AppConfig.advent_year}"
    expect(page).to have_no_link "Book of the year"

    travel_to Time.zone.local(AppConfig.advent_year, 12, 2, 0, 5)

    Question::PublishJob.perform_now

    visit root_path

    expect(page).to have_css(".cell:has(.dot)", text: "Book of the year")

    click_on "Book of the year"

    expect(page).to have_current_path(question_path(question))
    expect(page).to have_text "No one has answered yet. Be the first!"
    expect(page).to have_button "Leave your answer"

    visit root_path

    expect(page).to have_link "Book of the year"
    expect(page).to have_no_css(".cell:has(.dot)", text: "Book of the year")
  end
end
