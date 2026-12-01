require "system_helper"

describe "Reactions" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:reply) { create(:reply, question:, body: "<p>War and Peace</p>") }

  before { sign_in_as(user) }

  specify "user reacts to an answer from the picker and takes the reaction back" do
    create(:reaction, reactable: reply, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{reply.id}" do
      expect(page).to have_css(".item button[title='Love']")
      expect(page).to have_no_css(".item button[title='Like']")

      click_on "Add reaction"
      within("#reaction_picker_reply_#{reply.id}") { click_on "Like" }

      expect(page).to have_no_css("#reaction_picker_reply_#{reply.id}")
      expect(page).to have_css(".item button[title='Like'][aria-pressed='true']")
      expect(page).to have_css(".item form[action^='/reactions/'] button[title='Like']")
      expect(page.all(".item button").pluck(:title)).to eq(%w[Like Love])

      find(".item button[title='Love']").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")

      find(".item button[title='Like']").click

      expect(page).to have_no_css(".item button[title='Like']")
      expect(page).to have_css(".item button[title='Love']")
    end
  end

  specify "a click hides the tooltip of who reacted until the pointer leaves the chip" do
    create(:reaction, reactable: reply, kind: "heart", user: create(:user, name: "Bob"))

    visit question_path(question)

    within "#reply_#{reply.id}" do
      love = find(".item button[title='Love']")
      love.hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")

      love.click
      expect(page).to have_css(".item form[action^='/reactions/'] button[title='Love'][aria-pressed='true']")
      expect(page).to have_no_css("[role=tooltip]", text: "Bob")

      find(".add").hover
      find(".item button[title='Love']").hover
      expect(page).to have_css("[role=tooltip]", text: "Bob")
    end
  end

  specify "the chip and its counter change before the server answers" do
    visit question_path(question)

    chip = page.evaluate_script(<<~JS)
      (() => {
        document.querySelector("#reaction_picker_reply_#{reply.id} button[title='Like']").click()
        const chip = document.getElementById("reaction_like_reply_#{reply.id}")
        return {visible: getComputedStyle(chip).display !== "none", count: chip.querySelector(".count")?.textContent.trim(), pressed: chip.querySelector("button").getAttribute("aria-pressed")}
      })()
    JS

    expect(chip).to eq("visible" => true, "count" => "1", "pressed" => "true")
    within("#reply_#{reply.id}") { expect(page).to have_css("form[action$='/reactions/#{Reaction.last!.id}'] button[title='Like']") }

    hidden = page.evaluate_script(<<~JS)
      (() => {
        document.querySelector("#reaction_like_reply_#{reply.id} button").click()
        return getComputedStyle(document.getElementById("reaction_like_reply_#{reply.id}")).display === "none"
      })()
    JS

    expect(hidden).to be(true)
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
