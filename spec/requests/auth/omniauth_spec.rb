require "rails_helper"

describe "/auth/:provider/callback" do
  let(:auth_email) { "octocat@example.com" }
  let(:request) { post "/auth/developer/callback" }

  before do
    OmniAuth.config.mock_auth[:developer] = OmniAuth::AuthHash.new(
      provider: "developer", uid: "octocat", info: {email: auth_email, name: "Octocat"}
    )
    Rails.application.env_config["omniauth.auth"] = OmniAuth.config.mock_auth[:developer]
  end

  after { Rails.application.env_config.delete("omniauth.auth") }

  context "when not authenticated", :noauth do
    specify do
      expect { request }.to change(User.where(email: auth_email), :count).by(1)
      is_expected.to redirect_to("/")
    end

    context "when registration is closed" do
      around { |ex| AppConfig.with(oauth_registration: "closed", &ex) }

      specify do
        expect { request }.not_to change(User, :count)
        is_expected.to redirect_to("/auth/sign_in")
      end
    end
  end

  context "when connecting an account as a guest", :noauth do
    before { post "/auth/developer", params: {intent: "connect"} }

    specify do
      expect { request }.not_to change(User::OAuthProvider, :count)
      is_expected.to redirect_to("/auth/sign_in")
    end
  end

  context "when connecting an account" do
    before { post "/auth/developer", params: {intent: "connect"} }

    specify "connects the account to the current user" do
      expect { request }.to change(user.oauth_providers.where(provider: "developer", uid: "octocat"), :count).by(1)
        .and not_change(User, :count)
      is_expected.to redirect_to("/profile/edit")
    end

    context "when the account is connected to another user" do
      before { create(:user).oauth_providers.create!(provider: "developer", uid: "octocat") }

      specify do
        expect { request }.not_to change(User::OAuthProvider, :count)
        is_expected.to redirect_to("/profile/edit")
        expect(flash[:alert]).to eq("This account is connected to another user")
      end
    end

    context "when the account is already connected" do
      before { user.oauth_providers.create!(provider: "developer", uid: "octocat") }

      specify do
        expect { request }.not_to change(User::OAuthProvider, :count)
        is_expected.to redirect_to("/profile/edit")
        expect(flash[:notice]).to eq("Developer Login account connected")
      end
    end

    context "when another account of the provider is connected" do
      before { user.oauth_providers.create!(provider: "developer", uid: "other") }

      specify do
        expect { request }.not_to change(User::OAuthProvider, :count)
        expect(flash[:alert]).to eq("This provider has another connected account. Disconnect it first")
      end
    end

    context "when registration is closed" do
      around { |ex| AppConfig.with(oauth_registration: "closed", &ex) }

      specify do
        expect { request }.to change(user.oauth_providers, :count).by(1)
      end
    end
  end
end
