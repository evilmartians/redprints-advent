require "system_helper"

describe "Reactions", :chrome do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:reply) { create(:reply, question:, body: "<p>War and Peace</p>") }

  before { sign_in_as(user) }

  specify "user reacts to an answer from the picker and takes the reaction back" do
    create(:reaction, reactable: reply, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{reply.id}" do
      expect(page).to have_css(".item button[value='heart']")
      expect(page).to have_no_css(".item button[value='like']")

      click_on "Add reaction"
      within("#reaction_picker_reply_#{reply.id}") { click_on "Like" }

      expect(page).to have_no_css("#reaction_picker_reply_#{reply.id}")
      expect(page).to have_css(".item button[value='like'][aria-pressed='true']")
      expect(page).to have_css(".item form[action^='/reactions/'] button[value='like']")
      expect(page.all(".item button").pluck(:value)).to eq(%w[like heart])

      find(".item button[value='heart']").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")

      find(".item button[value='like']").click

      expect(page).to have_no_css(".item button[value='like']")
      expect(page).to have_css(".item button[value='heart']")
    end
  end

  specify "a click hides the tooltip of who reacted until the pointer leaves the chip" do
    create(:reaction, reactable: reply, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{reply.id}" do
      love = find(".item button[value='heart']")
      love.hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")

      love.click
      expect(page).to have_css(".item form[action^='/reactions/'] button[value='heart'][aria-pressed='true']")
      expect(page).to have_no_css("[role=tooltip]", text: "Bob")

      find(".add").hover
      find(".item button[value='heart']").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")
    end
  end

  specify "user sees reactions to an own answer but cannot react" do
    own = create(:reply, question:, user:, body: "<p>Anna Karenina</p>")
    create(:reaction, reactable: own, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{own.id}" do
      expect(page).to have_no_button "Like"
      expect(page).to have_no_button "Love"
      expect(page).to have_css("#reaction_heart_reply_#{own.id} .chip", text: "1")

      find("#reaction_heart_reply_#{own.id} .chip").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")
    end
  end
end
