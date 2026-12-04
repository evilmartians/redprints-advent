require "system_helper"

describe "Lightbox" do
  let(:user) { create(:user) }
  let(:question) { create(:question, title: "Show us your workplace") }
  let!(:reply) do
    create(:reply, question:, body: <<~HTML)
      <p>My desk this morning:</p>
      <div class="attachment-gallery">#{embed_fixture("images/cat.jpeg")}#{embed_fixture("images/planet.jpeg")}</div>
    HTML
  end

  before { sign_in_as(user) }

  specify "user opens an image of an answer and goes through the gallery" do
    visit question_path(question)

    within("#reply_#{reply.id}") { all("figure.attachment a").first.click }

    within "dialog[open]" do
      expect(page).to have_css("img[src*='cat.jpeg']")

      click_on "Next"
      expect(page).to have_css("img[src*='planet.jpeg']")

      click_on "Previous"
      expect(page).to have_css("img[src*='cat.jpeg']")

      click_on "Close"
    end

    expect(page).to have_no_css("dialog[open]")
    expect(page).to have_current_path(question_path(question))
  end

  specify "user goes through the gallery with the keyboard" do
    visit question_path(question)

    within("#reply_#{reply.id}") { all("figure.attachment a").last.click }

    within "dialog[open]" do
      expect(page).to have_css("img[src*='planet.jpeg']")

      page.send_keys(:right)
      expect(page).to have_css("img[src*='cat.jpeg']")

      page.send_keys(:left)
      expect(page).to have_css("img[src*='planet.jpeg']")
    end

    page.send_keys(:escape)

    expect(page).to have_no_css("dialog[open]")
  end
end
