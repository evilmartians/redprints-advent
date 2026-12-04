require "system_helper"

describe "Impersonation", :lightpanda do
  let_it_be(:admin) { create(:user, admin: true, name: "Carol") }
  let_it_be(:alien) { create(:user, name: "Alien") }

  before { sign_in_as(admin) }

  specify "admin views the app as another user and stops" do
    visit impersonate_path(id: alien.signed_id(purpose: :impersonate))

    expect(page).to have_text "You are viewing the app as Alien"
    expect(page).to have_css("header [aria-label='Alien']")

    click_on "Stop"

    expect(page).to have_no_text "You are viewing the app as"
    expect(page).to have_css("header [aria-label='Carol']")
  end
end
