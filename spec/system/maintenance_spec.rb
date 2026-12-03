require "system_helper"

describe "Maintenance mode" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let_it_be(:reply) { create(:reply, question:, user:, body: "<p>War and Peace</p>") }
  let_it_be(:other_reply) { create(:reply, question:, body: "<p>Anna Karenina</p>") }

  before do
    allow(Rails.env).to receive(:maintenance?).and_return(true)
    create(:reaction, reactable: other_reply, kind: "heart")
    sign_in_as(user)
  end

  specify "user reads the question but cannot change anything" do
    visit question_path(question)

    expect(page).to have_css("[role=status]", text: "Maintenance: you can read")
    expect(page).to have_text "War and Peace"
    expect(page).to have_text "Anna Karenina"

    expect(page).to have_no_css("#notifications_count")

    within "#reply_#{reply.id}" do
      expect(page).to have_no_button "Edit"
      expect(page).to have_no_button "Delete"
    end

    within "#reply_#{other_reply.id}" do
      expect(page).to have_css(".item .chip", text: "1")
      expect(page).to have_no_button "Add reaction"
      expect(page).to have_no_css(".item button")
    end

    visit question_path(create(:question, title: "Film of the year"))

    expect(page).to have_text "Film of the year"
    expect(page).to have_no_button "Leave your answer"
    expect(page).to have_no_editor
  end
end
