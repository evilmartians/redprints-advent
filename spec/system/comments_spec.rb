require "system_helper"

describe "Comments" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }

  before { sign_in_as(user) }

  specify "user comments on an answer and mentions someone" do
    reply = create(:reply, question:, user: create(:user, name: "Ann Lee"), body: "<p>War and Peace</p>")
    bob = create(:user, name: "Bob Cat")

    visit question_path(question)

    within "#reply_#{reply.id}" do
      click_on "Reply"

      with_editor(".composer") do |editor|
        editor.send_keys("Too long for a December read, @")
        # We need to wait for the mentions prompt to initialize before continuing typing
        expect(page).to have_css(".lexxy-prompt-menu--visible .lexxy-prompt-menu__item", count: 3)
        editor.type("Bo")
        expect(page).to have_css(".lexxy-prompt-menu--visible .lexxy-prompt-menu__item", count: 1)
        expect(page).to have_css(".lexxy-prompt-menu--visible .lexxy-prompt-menu__item", text: "Bob Cat")
        editor.type(:Enter)
      end
    end

    within "#reply_#{reply.id}" do
      within(".composer") do
        click_on "Reply"
      end

      expect(page).to have_button "Comments (1)"
      expect(find_button("Comments (1)")).to have_css("[aria-label='Kraken']")
      expect(page).to have_css(".comment", text: "Kraken")
      expect(page).to have_css(".comment .content", text: "Too long for a December read")
      expect(page).to have_link "@Bob Cat", href: "/people/@#{bob.nickname}"
      within(".comment") { expect(page).to have_no_editor }
      expect(page).to have_no_css(".composer lexxy-editor", text: "Too long")
    end
  end

  context "with comments" do
    let_it_be(:reply) { create(:reply, question:, body: "<p>Anna Karenina</p>") }
    let_it_be(:comment) { create(:comment, reply:, user:, body: "<p>Read it twice</p>") }

    before_all { create_list(:comment, 2, reply:) }

    specify "user reacts to the answer with the thread open, edits and deletes a comment" do
      visit question_path(question)

      within "#reply_#{reply.id}" do
        click_on "Comments (3)"
        expect(page).to have_css("#comment_#{comment.id}")

        within "#reactions_reply_#{reply.id}" do
          click_on "Add reaction"
          within("#reaction_picker_reply_#{reply.id}") { click_on "Love" }
          expect(page).to have_css(".item form[action^='/reactions/'] button[value='heart'][aria-pressed='true']")
        end

        expect(page).to have_no_css("#reaction_heart_comment_#{comment.id}")

        within "#comment_#{comment.id}" do
          expect(page).to have_text "Read it twice"

          click_on "Edit"

          with_editor do |editor|
            editor.send_keys([:control, :end], " (and loved it)")
          end

          click_on "Save"
        end
      end

      within "#comment_#{comment.id}" do
        expect(page).to have_css(".content", text: "Read it twice (and loved it)")
        expect(page).to have_no_editor
        expect(page).to have_css(".author", text: "edited")
      end

      accept_confirm do
        within("#comment_#{comment.id}") do
          click_on "Delete"
        end
      end

      expect(page).to have_text "Your comment is deleted"

      within "#reply_#{reply.id}" do
        expect(page).to have_button "Comments (2)"
        expect(page).to have_css(".comment", count: 2)
        expect(page).to have_no_css("#comment_#{comment.id}")
      end
    end
  end
end
