require "rails_helper"

describe "/people" do
  let_it_be(:person) { create(:user, nickname: "carol") }
  let_it_be(:question) { create(:question) }
  let_it_be(:reply) { create(:reply, question:, user: person) }

  describe "GET /@:nickname" do
    let(:request) { get person_path("carol") }

    specify do
      is_expected.to have_http_status(:ok)
    end

    specify "unknown nickname" do
      get person_path("nobody")

      expect(response).to have_http_status(:not_found)
    end

    context "N+1", :n_plus_one do
      populate do |n|
        # Text-only replies: Action Text locates the attachments of each rich text in one query (one per reply, not per page),
        # see https://github.com/rails/rails/pull/58173
        create_list(:question, n).each do |other_question|
          create(:reply, question: other_question, user: person)
        end
      end

      specify do
        expect { get person_path("carol") }.to perform_constant_number_of_queries
      end
    end
  end
end
