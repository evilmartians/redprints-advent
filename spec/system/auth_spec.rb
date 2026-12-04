require "system_helper"

describe "Authentication", :lightpanda do
  let_it_be(:user) { create(:user, name: "Vova", email: "admin@evilmartians.com") }

  describe "login" do
    it "via OAuth (developer)" do
      visit root_url

      expect(page).to have_text "Sign in to open the advent calendar"
      expect(page).to have_current_path "/auth/sign_in"

      click_on "Sign in with Developer Login"

      # OmniAuth dev login page
      expect(page).to have_text "User Info"
      expect(page).to have_current_path "/auth/developer"

      fill_in "Name", with: "Vova"
      fill_in "Email", with: "admin@evilmartians.com"

      click_on "Sign In"

      expect(page).to have_text "December #{AppConfig.advent_year}"

      expect(page).to have_current_path("/")

      within "body > header" do
        expect(page).to have_css "[aria-label='Vova']"
      end
    end
  end

  describe "logout" do
    before { sign_in_as(user) }

    it "redirects to the sign in page" do
      visit root_url

      expect(page).to have_text "December #{AppConfig.advent_year}"

      expect(page).to have_current_path("/")

      within "body > header" do
        expect(page).to have_css "[aria-label='Vova']"

        click_on "Log out", visible: :all
      end

      expect(page).to have_text "Sign in to open the advent calendar"
      expect(page).to have_current_path "/auth/sign_in"
    end
  end
end
