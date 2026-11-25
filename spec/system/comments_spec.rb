require "system_helper"

describe "Comments" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }

  before { sign_in_as(user) }

  specify "user comments on an answer" do
    reply = create(:reply, question:, body: "<p>War and Peace</p>")

    visit question_path(question)

    within "#reply_#{reply.id}" do
      click_on "Reply"

      with_editor(".composer") do |editor|
        editor.send_keys("Too long for a December read")
      end

      within(".composer") { click_on "Reply" }
    end

    # The thread is closed after the page reloads
    within "#reply_#{reply.id}" do
      click_on "Comments (1)"

      expect(page).to have_css(".comment", text: "Kraken")
      expect(page).to have_text "Too long for a December read"
    end
  end

  context "with comments" do
    let_it_be(:reply) { create(:reply, question:, body: "<p>Anna Karenina</p>") }
    let_it_be(:comment) { create(:comment, reply:, user:, body: "<p>Read it twice</p>") }

    before_all { create_list(:comment, 2, reply:) }

    specify "user edits and deletes a comment" do
      visit question_path(question)

      within "#reply_#{reply.id}" do
        click_on "Comments (3)"

        within "#comment_#{comment.id}" do
          expect(page).to have_text "Read it twice"

          click_on "Edit"

          with_editor do |editor|
            editor.send_keys([:control, :end], " (and loved it)")
          end

          click_on "Save"
        end
      end

      # The thread is closed after the page reloads
      within "#reply_#{reply.id}" do
        expect(page).to have_no_editor

        click_on "Comments (3)"

        within "#comment_#{comment.id}" do
          expect(page).to have_text "Read it twice (and loved it)"
        end
      end

      accept_confirm do
        within("#comment_#{comment.id}") do
          click_on "Delete"
        end
      end

      expect(page).to have_text "Your comment is deleted"

      within "#reply_#{reply.id}" do
        click_on "Comments (2)"

        expect(page).to have_no_css("#comment_#{comment.id}")
      end
    end
  end
end
