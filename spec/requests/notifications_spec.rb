require "rails_helper"

describe "/notifications" do
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let(:reply) { create(:reply, question:, user:) }
  let_it_be(:another_user) { create(:user, name: "Bob") }

  let!(:notification) { ReactionNotifier.with(record: create(:reaction, reactable: reply, user: another_user)).deliver.notifications.first }

  before do
    other_reply = create(:reply, question:)
    ReactionNotifier.with(record: create(:reaction, reactable: other_reply, user:)).deliver
  end

  describe "GET /" do
    let(:request) { get notifications_path }

    specify do
      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Bob", "Book of the year")
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:reply, n, question:).each do |other_reply|
          comment = create(:comment, reply: other_reply, user:)
          ReactionNotifier.with(record: create(:reaction, reactable: comment, user: create(:user, :with_avatar))).deliver
        end
      end

      specify do
        expect { get notifications_path }.to perform_constant_number_of_queries
      end
    end
  end

  describe "GET /:id" do
    let(:request) { get notification_path(notification) }

    specify do
      expect { request }.to change { notification.reload.read_at }.from(nil)
      is_expected.to redirect_to("/questions/#{question.id}#reply_#{reply.id}")
    end

    specify "of another user" do
      notification.update!(recipient: another_user)

      is_expected.to have_http_status(:not_found)
    end
  end

  describe "DELETE /:id" do
    let(:request) { delete notification_path(notification) }

    specify do
      expect { request }.to change { notification.reload.read_at }.from(nil)
      is_expected.to redirect_to("/notifications")
      expect(response).to have_http_status(:see_other)
    end
  end

  describe "DELETE /" do
    let(:request) { delete notifications_path }

    specify do
      expect { request }.to change { user.notifications.unread.count }.from(1).to(0)
      is_expected.to redirect_to("/notifications")
    end
  end
end
