require "rails_helper"

describe "/auth/magic_links", :noauth do
  describe "POST /" do
    let(:form_params) { {email: user.email} }
    let(:params) { {auth_magic_link: form_params} }

    let(:request) { post auth_magic_links_path, params: }

    specify do
      expect { request }.to have_enqueued_mail(UserMailer, :magic_link)
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Check your inbox")
    end

    context "when user doesn't exist" do
      before { form_params[:email] = "unknown@example.com" }

      specify do
        expect { request }.not_to have_enqueued_mail
        expect(response.body).to include("Check your inbox")
      end
    end
  end

  describe "GET /:id" do
    let(:token) { Auth::MagicLink.generate_for(user) }
    let(:request) { get auth_magic_link_path(id: token) }

    specify do
      is_expected.to redirect_to("/")
    end

    context "with a saved path" do
      before { get question_path(create(:question)) }

      specify do
        is_expected.to redirect_to(%r{/questions/\d+})
      end
    end

    context "with invalid token" do
      let(:token) { "invalid" }

      specify do
        is_expected.to redirect_to("/auth/sign_in")
      end
    end
  end
end
