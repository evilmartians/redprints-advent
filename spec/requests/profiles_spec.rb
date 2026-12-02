require "rails_helper"

describe "/profile" do
  describe "GET /edit" do
    let(:request) { get edit_profile_path }

    specify do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include(user.email)
      expect(response.body).to include("Developer Login")
    end
  end

  describe "PATCH /" do
    let(:form_params) { {name: "New Name", ui_settings: {content_locale: "es", week_start: "0"}} }
    let(:params) { {user: form_params} }

    let(:request) { patch profile_path, params: }

    specify do
      is_expected.to redirect_to("/profile/edit")

      expect(user.reload.name).to eq("New Name")
      expect(user.ui_settings).to have_attributes(content_locale: "es", week_start: 0)
    end

    specify "avatar" do
      form_params[:avatar] = fixture_file_upload(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg")

      is_expected.to redirect_to("/profile/edit")
      expect(user.reload.avatar).to be_attached
    end

    specify "avatar with an invalid nickname" do
      form_params.merge!(nickname: "Not valid!", avatar: fixture_file_upload(Rails.root.join("spec/fixtures/images/pixel.jpeg"), "image/jpeg"))

      is_expected.to have_http_status(:unprocessable_content)
      expect(user.reload.avatar).not_to be_attached
    end

    specify "UI locale" do
      form_params[:ui_settings][:ui_locale] = "ru"

      is_expected.to redirect_to("/profile/edit")
      expect(user.reload.ui_settings.ui_locale).to eq("ru")
    end

    specify "time zone" do
      form_params[:ui_settings][:time_zone] = "Asia/Tokyo"

      is_expected.to redirect_to("/profile/edit")
      expect(user.reload.ui_settings.time_zone).to eq("Asia/Tokyo")
    end

    specify "showing translations automatically" do
      form_params[:ui_settings][:auto_translate_content] = "1"

      is_expected.to redirect_to("/profile/edit")
      expect(user.reload.ui_settings.auto_translate_content).to be(true)
    end

    specify "nickname" do
      form_params[:nickname] = "kraken"

      is_expected.to redirect_to("/profile/edit")
      expect(user.reload.nickname).to eq("kraken")
    end

    specify "taken nickname" do
      create(:user, nickname: "kraken")
      form_params[:nickname] = "kraken"

      is_expected.to have_http_status(:unprocessable_content)
    end

    context "with invalid params" do
      before { form_params[:name] = "" }

      specify do
        is_expected.to have_http_status(:unprocessable_content)
        expect(user.reload.name).not_to eq("")
      end
    end
  end

  describe "DELETE /oauth_providers/:id" do
    let!(:oauth_provider) { user.oauth_providers.create!(provider: "developer", uid: "octocat") }
    let(:request) { delete profile_oauth_provider_path(oauth_provider) }

    specify do
      expect { request }.to change(user.oauth_providers, :count).by(-1)
      is_expected.to redirect_to("/profile/edit")
    end
  end
end
