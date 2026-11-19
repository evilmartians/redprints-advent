require "rails_helper"

describe "/questions" do
  let_it_be(:question) { create(:question, title: "First pic", publish_day: 1) }

  describe "GET /" do
    it "shows the advent calendar" do
      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("December #{AppConfig.advent_year}")
      expect(response.body).to include("First pic")
    end

    it "shows content in the user's content locale" do
      question.update!(translations: [{locale: "es", fields: {title: "Primera foto"}}])

      get root_path, headers: {"Accept-Language" => "es"}

      expect(response.body).to include("Primera foto")
    end
  end

  describe "GET /questions/:id" do
    let_it_be(:reply) { create(:reply, question:, body: "My answer") }

    it "shows the question with replies" do
      get question_path(question)

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("First pic")
      expect(response.body).to include("Answers (1)")
      expect(response.body).to include("My answer")
    end
  end
end
