require "system_helper"

describe "New replies" do
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:user) { create(:user) }
  let_it_be(:bob) { create(:user, name: "Bob") }

  before_all do
    travel_to(2.hours.ago) { create(:reply, question:, body: "<p>War and Peace</p>") }
    travel_to(1.hour.ago) { create(:reply, question:, body: "<p>Anna Karenina</p>") }
  end

  specify "the newest replies go first, and a viewer sees a banner when someone answers" do
    sign_in_as(user)
    visit question_path(question)

    expect(page).to have_css("turbo-cable-stream-source[connected]", visible: :all)
    expect(page.text.index("Anna Karenina")).to be < page.text.index("War and Peace")

    using_session(:bob) do
      sign_in_as(bob)
      visit question_path(question)

      click_on "Leave your answer"
      with_editor(".new-reply") { it.send_keys("The Master and Margarita") }
      click_on "Save"

      expect(page).to have_no_button "Leave your answer"
      expect(page).to have_no_link "New replies"
    end

    click_on "New replies"

    expect(page).to have_text "The Master and Margarita"
    expect(page).to have_no_link "New replies"
    expect(page.text.index("The Master and Margarita")).to be < page.text.index("Anna Karenina")
  end
end
