require "system_helper"

describe "Live updates of a question" do
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:user) { create(:user) }
  let_it_be(:bob) { create(:user, name: "Bob") }

  let_it_be(:war_and_peace) { travel_to(2.hours.ago) { create(:reply, question:, body: "<p>War and Peace</p>") } }
  let_it_be(:anna_karenina) { travel_to(1.hour.ago) { create(:reply, question:, body: "<p>Anna Karenina</p>") } }

  specify "a viewer sees a banner when someone answers, and the reactions of others right away" do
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

    within("#reply_#{anna_karenina.id}") { expect(page).to have_no_css(".item button[title='Love']") }

    using_session(:bob) do
      within "#reply_#{anna_karenina.id}" do
        click_on "Add reaction"
        within("#reaction_picker_reply_#{anna_karenina.id}") { click_on "Love" }
        expect(page).to have_css(".item form[action^='/reactions/'] button[title='Love']")
      end
    end

    within "#reply_#{anna_karenina.id}" do
      expect(page).to have_css(".item button[title='Love'][aria-pressed='false']")
      expect(page).to have_css("#reaction_heart_reply_#{anna_karenina.id} .count", text: "1")

      find(".item button[title='Love']").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")
    end
  end
end
