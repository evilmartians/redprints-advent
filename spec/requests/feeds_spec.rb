require "rails_helper"

describe "/feed" do
  describe "GET /" do
    let_it_be(:reply) { create(:reply, body: embed_fixture("images/pixel.jpeg")) }
    let(:params) { {} }
    let(:headers) { {} }
    let(:request) { get "/feed", params:, headers: }
    let(:cursor) { GearedPagination::Recordset.new(Reply.all, ordered_by: {created_at: :desc, id: :desc}).page(nil).next_param }

    specify do
      expect { request }.not_to change(user.question_visits, :count)
      is_expected.to have_http_status(:ok)
    end

    specify "as a guest", :noauth do
      is_expected.to redirect_to(auth_sign_in_path)
    end

    specify "with a page parameter outside a frame" do
      params[:page] = cursor
      is_expected.to have_http_status(:ok)
    end

    context "loading earlier replies" do
      let(:headers) { {"Turbo-Frame" => "feed_#{cursor}"} }

      specify "after the remaining replies disappeared" do
        params[:page] = cursor
        is_expected.to have_http_status(:ok)
      end

      specify "without a cursor" do
        is_expected.to have_http_status(:bad_request)
      end

      specify "with a different target" do
        headers["Turbo-Frame"] = "feed_other"
        params[:page] = cursor
        is_expected.to have_http_status(:bad_request)
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        n.times do
          create(:reply, user: create(:user, :with_avatar))
        end
      end

      specify do
        expect { get feed_path }.to perform_constant_number_of_queries
      end
    end
  end
end
