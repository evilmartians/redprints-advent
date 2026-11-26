require "rails_helper"

describe "/replies/:reply_id/subscription" do
  let_it_be(:question) { create(:question) }
  let_it_be(:reply) { create(:reply, question:) }

  describe "POST /" do
    let(:request) { post reply_subscription_path(reply) }

    specify do
      expect { request }.to change(reply.subscriptions.where(user:, active: true), :count).by(1)
      is_expected.to redirect_to("/questions/#{question.id}")
    end

    specify "turns on a subscription that is off" do
      subscription = create(:subscription, reply:, user:, active: false)

      expect { request }.to change { subscription.reload.active }.to(true)
    end

    context "when the question is not active" do
      before { question.update!(active: false) }

      specify do
        is_expected.to have_http_status(:not_found)
      end
    end
  end

  describe "DELETE /" do
    let(:request) { delete reply_subscription_path(reply) }

    specify "turns the subscription off and keeps it" do
      subscription = create(:subscription, reply:, user:)

      expect { request }.to change { subscription.reload.active }.to(false)
      expect(response).to have_http_status(:see_other)
    end

    specify "without a subscription" do
      expect { request }.to change(reply.subscriptions.where(user:, active: false), :count).by(1)
    end
  end
end
