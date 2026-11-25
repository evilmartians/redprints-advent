require "system_helper"

describe "Reactions" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:reply) { create(:reply, question:, body: "<p>War and Peace</p>") }

  before { sign_in_as(user) }

  specify "user reacts to an answer and takes the reaction back" do
    create(:reaction, reactable: reply, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{reply.id}" do
      click_on "Like"

      expect(page).to have_css("button[title='Like'][aria-pressed='true']")
      expect(page).to have_css(".count", text: "1")

      find_button("Love").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")

      click_on "Like"

      expect(page).to have_css("button[title='Like'][aria-pressed='false']")
    end
  end

  specify "user sees reactions to an own answer but cannot react" do
    own = create(:reply, question:, user:, body: "<p>Anna Karenina</p>")
    create(:reaction, reactable: own, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{own.id}" do
      expect(page).to have_no_button "Like"
      expect(page).to have_no_button "Love"
      expect(page).to have_css(".chip[title='Love']", text: "1")

      find(".chip[title='Love']").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")
    end
  end
end
