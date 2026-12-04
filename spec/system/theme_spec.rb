require "system_helper"

describe "Theme", :chrome do
  let(:user) { create(:user) }

  before { sign_in_as(user) }

  specify "user switches to the dark theme, and the choice stays on the next pages" do
    visit root_path

    within ".header" do
      expect(page).to have_css(".moon")
      expect(page).to have_no_css(".sun")

      click_on "Toggle theme"

      expect(page).to have_css(".sun")
      expect(page).to have_no_css(".moon")
    end

    visit edit_profile_path

    within ".header" do
      expect(page).to have_css(".sun")
      expect(page).to have_no_css(".moon")

      click_on "Toggle theme"

      expect(page).to have_css(".moon")
    end
  end
end
