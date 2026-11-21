require "rails_helper"

describe "/questions" do
  let_it_be(:question) { create(:question, title: "First pic", publish_day: 1) }

  describe "GET /" do
    let(:request) { get root_path }

    it "redirects to the sign in page when not authenticated", :noauth do
      is_expected.to redirect_to("/auth/sign_in")
    end

    it "shows the advent calendar" do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("December #{AppConfig.advent_year}")
      expect(response.body).to include("First pic")
    end

    context "when the user reads in Spanish" do
      let(:user) { create(:user, ui_settings: {content_locale: "es"}) }

      before { question.update!(translations: [{locale: "es", fields: {title: "Primera foto"}}]) }

      it "shows content in the user's content locale" do
        is_expected.to have_http_status(:ok)
        expect(response.body).to include("Primera foto")
      end
    end
  end

  describe "GET /questions/:id" do
    let_it_be(:reply) { create(:reply, question:, body: "My answer") }

    let(:request) { get question_path(question) }

    it "shows the question with replies" do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("First pic")
      expect(response.body).to include("Answers (1)")
      expect(response.body).to include("My answer")
    end
  end
end
