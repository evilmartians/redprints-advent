require "system_helper"

describe "Live updates of a question" do
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:user) { create(:user) }
  let_it_be(:bob) { create(:user, name: "Bob") }

  let_it_be(:war_and_peace) { travel_to(2.hours.ago) { create(:reply, question:, body: "<p>War and Peace</p>") } }
  let_it_be(:anna_karenina) { travel_to(1.hour.ago) { create(:reply, question:, body: "<p>Anna Karenina</p>") } }
  let_it_be(:my_comment) { create(:comment, reply: anna_karenina, user:, body: "<p>Read it twice</p>") }

  specify "a viewer sees a banner when someone answers, and the reactions and comments of others right away" do
    sign_in_as(user)
    visit question_path(question)

    expect(page).to have_turbo_stream_connected(question, :live)
    expect(page.text.index("Anna Karenina")).to be < page.text.index("War and Peace")

    using_session(:bob) do
      sign_in_as(bob)
      visit question_path(question)
      expect(page).to have_turbo_stream_connected(question, :live)

      click_on "Leave your answer"
      with_editor(".new-reply") { it.send_keys("The Master and Margarita") }
      click_on "Save"
    end

    expect(page).to have_link "New replies"
    using_session(:bob) { expect(page).to have_no_link "New replies" }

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

      click_on "Comments (1)"
      expect(page).to have_turbo_stream_connected(anna_karenina, :comments)

      with_editor(".composer") { it.send_keys("My draft") }
    end

    using_session(:bob) do
      within "#reply_#{anna_karenina.id}" do
        click_on "Comments (1)"
        with_editor(".composer") { it.send_keys("Too long for December") }
        within(".composer") { click_on "Reply" }

        expect(page).to have_css(".comment .content", text: "Too long for December")
      end
    end

    bob_comment = Comment.find_by!(user: bob)

    within "#reply_#{anna_karenina.id}" do
      expect(page).to have_button "Comments (2)"
      expect(page).to have_css("#comment_#{bob_comment.id} .content", text: "Too long for December")
      expect(page).to have_css(".composer lexxy-editor", text: "My draft")

      within("#comment_#{my_comment.id}") do
        click_on "Edit"
        expect(page).to have_editor
      end
    end

    using_session(:bob) do
      within "#comment_#{bob_comment.id}" do
        click_on "Edit"
        with_editor { it.send_keys([:control, :end], " (but worth it)") }
        click_on "Save"

        expect(page).to have_css(".content", text: "Too long for December (but worth it)")
      end

      accept_confirm do
        within("#comment_#{bob_comment.id}") { click_on "Delete" }
      end

      expect(page).to have_no_css("#comment_#{bob_comment.id}")
    end

    within "#reply_#{anna_karenina.id}" do
      expect(page).to have_no_css("#comment_#{bob_comment.id}")
      expect(page).to have_button "Comments (1)"
      expect(page).to have_css(".composer lexxy-editor", text: "My draft")
      within("#comment_#{my_comment.id}") { expect(page).to have_editor }
    end

    using_session(:bob) do
      within "#reply_#{war_and_peace.id}" do
        click_on "Reply"
        with_editor(".composer") { it.send_keys("Worth every page") }
        within(".composer") { click_on "Reply" }

        expect(page).to have_button "Comments (1)"
      end
    end

    within("#reply_#{war_and_peace.id}") { expect(page).to have_button "Comments (1)" }
  end
end
