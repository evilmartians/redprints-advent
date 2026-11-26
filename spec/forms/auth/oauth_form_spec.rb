require "rails_helper"

describe Auth::OAuthForm do
  let(:email) { "exAmplE@evilmartians.com " }
  let(:params) { {provider: "test-provider", uid: "test-uid", email:, name: "Alien"} }

  subject(:form) { described_class.new(params) }

  describe "#save" do
    context "when user doesn't exist" do
      it "creates a new user, account and oauth credentials" do
        new_user_scope = User.where(email: "example@evilmartians.com", name: "Alien")

        expect { form.save }.to change(new_user_scope, :count).by(1)
          .and change(User::OAuthProvider.where(uid: "test-uid", provider: "test-provider").joins(:user).merge(new_user_scope), :count).by(1)
      end

      it "uses the provider's login as the nickname" do
        params[:nickname] = "Alien42"

        expect(form.save.nickname).to eq("alien42")
      end

      it "fills the user settings" do
        params[:ui_settings] = User::UISettings.from_locale("es-MX")

        user = form.save

        expect(user.ui_settings.content_locale).to eq("es")
        expect(user.ui_settings.week_start).to eq(0)
      end
    end

    context "when user exists" do
      let_it_be(:user) { create(:user, email: "example@evilmartians.com", name: "Vasya") }

      it "doesn't create a new user" do
        expect { form.save }.not_to change(User, :count)

        expect(user.reload.name).to eq("Vasya")
      end
    end

    context "when registration is closed" do
      around { |ex| AppConfig.with(oauth_registration: "closed", &ex) }

      it "rejects authentication attempt" do
        is_expected.not_to be_valid

        expect(form.errors.full_messages).to include("Sign up with this account is not available. Ask for an invitation")
      end

      context "when user exists" do
        let_it_be(:user) { create(:user, email: "example@evilmartians.com") }

        it "signs in the user" do
          expect(form.save).to eq(user)
        end
      end

      context "when the account is connected" do
        let_it_be(:user) { create(:user, email: "other@example.com") }

        before { user.oauth_providers.create!(provider: "test-provider", uid: "test-uid") }

        it "signs in the user" do
          expect(form.save).to eq(user)
        end
      end
    end

    context "when registration is limited to domains" do
      around { |ex| AppConfig.with(oauth_registration: "domains", oauth_registration_domains: %w[evilmartians.com], &ex) }

      it "creates a user with an email from the domains" do
        expect { form.save }.to change(User, :count).by(1)
      end

      context "when not a martian" do
        let(:email) { "palkan@fromearth.com" }

        it "rejects authentication attempt" do
          is_expected.not_to be_valid

          expect(form.errors.full_messages).to include("Sign up with this account is not available. Ask for an invitation")
        end
      end
    end
  end
end
