require "system_helper"

describe "Replies" do
  let_it_be(:user) { create(:user, name: "Kraken") }
  let_it_be(:question) { create(:question, title: "Book of the year", body: "<p>Which book you'd recommend us to read?</p>") }

  before do
    sign_in_as(user)
  end

  specify "user can post a reply with an image" do
    create_list(:reply, 3, question:, body: "<p>#{"My favorite book this year is a long story about a cat. " * 20}</p>")

    visit question_path(question)

    expect(page).to have_text "Book of the year"
    expect(page).to have_text "Which book you'd recommend us to read?"

    click_on "Leave your answer"

    with_editor(".new-reply") do |editor|
      editor.send_keys("My pick is ")
      editor.toggle_command("bold")
      editor.send_keys("Cat is all you need")
      editor.attach_image(Rails.root.join("spec/fixtures/images/pixel.jpeg"))
    end

    scroll_to find_button("Save")
    expect(page.evaluate_script("window.scrollY")).to be_positive

    click_on "Save"

    within "#reply_#{user.replies.last!.id}" do
      expect(page).to have_css("strong", text: "Cat is all you need")
      expect(page).to have_css("figure.attachment img")
    end

    expect(page).to have_text "Answers (4)"
    expect(page).to have_no_button "Leave your answer"
    expect(page.evaluate_script("window.scrollY")).to be_positive

    visit root_path

    expect(page).to have_css("a[data-answered='true']", text: "Book of the year")
  end

  specify "user attaches a file of an unsupported type" do
    visit question_path(question)

    click_on "Leave your answer"

    with_editor(".new-reply") do |editor|
      page.attach_file(Rails.root.join("spec/fixtures/images/photo.heic")) { editor.toggle_command("uploadImage") }
    end

    expect(page).to have_css("[role='alert']", text: "Unsupported file type")
    expect(page).to have_no_css(".new-reply figure.attachment")
  end

  specify "user can edit and delete an answer" do
    reply = create(:reply, question:, user:, body: "<p>Inertia Rails</p>", created_at: Time.utc(AppConfig.advent_year, 12, 1, 22, 30))
    page.driver.browser.page.command("Emulation.setTimezoneOverride", timezoneId: "Asia/Tokyo")

    visit root_path
    visit question_path(question)

    expect(page).to have_text "Book of the year"
    expect(page).to have_no_button "Leave your answer"

    within "#reply_#{reply.id}" do
      expect(page).to have_text "Inertia Rails"
      expect(page).to have_css("time", text: "Dec 2, 7:30 AM")

      click_on "Edit"

      with_editor do |editor|
        editor.send_keys([:control, :end], " (just released!)")
      end

      click_on "Save"
    end

    within "#reply_#{reply.id}" do
      expect(page).to have_no_editor
      expect(page).to have_text "Inertia Rails (just released!)"
    end

    accept_confirm do
      within("#reply_#{reply.id}") do
        click_on "Delete"
      end
    end

    expect(page).to have_text "Your answer is deleted"
    expect(page).to have_button "Leave your answer"
  end

  specify "save an empty answer" do
    visit question_path(question)

    click_on "Leave your answer"

    within ".new-reply" do
      click_on "Save"

      expect(page).to have_text "Body can't be blank"
      expect(page).to have_editor
    end
  end
end
