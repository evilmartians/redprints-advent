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

    it "shows only active questions" do
      create(:question, title: "Not yet", active: false, publish_day: 2)

      is_expected.to have_http_status(:ok)
      expect(response.body).not_to include("Not yet")
    end

    context "when the user reads in Spanish" do
      let(:user) { create(:user, ui_settings: {content_locale: "es"}) }

      before { question.update!(translations: [{locale: "es", fields: {title: "Primera foto"}}]) }

      it "shows content in the user's content locale" do
        is_expected.to have_http_status(:ok)
        expect(response.body).to include("Primera foto")
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        questions = (2..n + 1).map do |day|
          question = create(:question, publish_day: day)

          [create(:reply, question:, user:), create(:reply, question:, user: create(:user, :with_avatar))].each do |reply|
            create(:reaction, reactable: reply)
            create(:comment, reply:).then { create(:reaction, reactable: it) }
          end

          question
        end

        # generate visits
        users = User.all.to_a
        questions.each do |question|
          users.sample(2).each { question.visit!(it) }
        end
      end

      specify do
        expect { get root_path }.to perform_constant_number_of_queries
      end
    end
  end

  describe "GET /questions/:id" do
    let_it_be(:reply) { create(:reply, question:, body: "My answer") }

    let(:request) { get question_path(question) }

    it "creates a visit" do
      expect { request }.to change(user.question_visits.where(question:), :count).by(1)
    end

    context "in maintenance mode" do
      before { allow(Rails.env).to receive(:maintenance?).and_return(true) }

      it "shows the question without a visit" do
        expect { request }.not_to change(Question::UserVisit, :count)
        is_expected.to have_http_status(:ok)
      end
    end

    it "shows the question with replies" do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("First pic")
      expect(response.body).to include("Answers (1)")
      expect(response.body).to include("My answer")
    end

    context "when the question is not active" do
      before { question.update!(active: false) }

      specify do
        is_expected.to have_http_status(:not_found)
      end

      context "when admin" do
        let(:user) { create(:user, admin: true) }

        specify do
          is_expected.to have_http_status(:ok)
        end
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        n.times do
          reply = create(:reply, question:, user: create(:user, :with_avatar))
          create(:reaction, reactable: reply, user: create(:user, :with_avatar))
          create(:reaction, reactable: reply, user:, kind: "heart")
          create(:comment, reply:, user: create(:user, :with_avatar)).then { create(:reaction, reactable: it, user:) }
          create(:comment, reply:, user:).then { create(:reaction, reactable: it, user: create(:user, :with_avatar)) }
          create(:subscription, reply:, user:)
          create(:subscription, reply:, active: false)
        end
      end

      specify do
        expect { get question_path(question) }.to perform_constant_number_of_queries
      end
    end
  end
end
