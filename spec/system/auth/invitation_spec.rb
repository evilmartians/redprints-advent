require "system_helper"

describe "Invitations", :lightpanda do
  specify "join via an invitation, connect an account, and sign in with it" do
    Avo::Resources::User::InviteAction.new.handle(query: [], fields: {email: "invited@example.com"})

    perform_enqueued_jobs

    open_email("invited@example.com")
    current_email.click_link "Accept the invitation"

    expect(page).to have_text "You are invited as invited@example.com"

    fill_in "Name", with: "Invited Alien"
    click_on "Join"

    expect(page).to have_current_path(edit_profile_path)
    expect(page).to have_text "Welcome!"

    within "li", text: "Developer Login" do
      expect(page).to have_text "Not connected"
      click_on "Connect"
    end

    expect(page).to have_text "User Info"

    fill_in "Name", with: "Octocat"
    fill_in "Email", with: "octocat@example.com"
    click_on "Sign In"

    expect(page).to have_current_path(edit_profile_path)
    expect(page).to have_text "Developer Login account connected"

    within "li", text: "Developer Login" do
      expect(page).to have_text "Connected"
    end

    within "body > header" do
      click_on "Log out", visible: :all
    end

    expect(page).to have_current_path(auth_sign_in_path)

    click_on "Sign in with Developer Login"

    fill_in "Name", with: "Octocat"
    fill_in "Email", with: "octocat@example.com"
    click_on "Sign In"

    expect(page).to have_current_path(root_path)

    within "body > header" do
      expect(page).to have_css "[aria-label='Invited Alien']"
    end

    expect(User.where(email: "octocat@example.com")).not_to exist
  end

  specify "open an invitation for an existing account" do
    Avo::Resources::User::InviteAction.new.handle(query: [], fields: {email: "invited@example.com"})

    perform_enqueued_jobs

    create(:user, email: "invited@example.com")

    open_email("invited@example.com")
    current_email.click_link "Accept the invitation"

    expect(page).to have_current_path(auth_sign_in_path)
    expect(page).to have_text "An account with this email exists"
  end
end
