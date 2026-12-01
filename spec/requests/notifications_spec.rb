require "rails_helper"

describe "/notifications" do
  let_it_be(:question) { create(:question, title: "Book of the year") }
  let(:reply) { create(:reply, question:, user:) }
  let_it_be(:another_user) { create(:user, name: "Bob") }

  let!(:notification) { deliver(:reaction, reactable: reply, user: another_user).notifications.first }

  before do
    other_reply = create(:reply, question:)
    deliver(:reaction, reactable: other_reply, user:)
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
          deliver(:reaction, reactable: comment, user: create(:user, :with_avatar))
          create(:subscription, reply: other_reply, user:)
          deliver(:comment, reply: other_reply, user: create(:user, :with_avatar))
          followee = create(:user, :with_avatar)
          user.follows.create!(followee:)
          deliver(:reply, question:, user: followee)
          deliver(:reply, question:, user: create(:user, :with_avatar), body: "<p>Hi #{mention(user)}</p>", via: MentionNotifier)
          deliver(:comment, reply: other_reply, user: create(:user, :with_avatar), body: "<p>Hi #{mention(user)}</p>", via: MentionNotifier)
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
      is_expected.to redirect_to("/questions/#{question.id}")
    end

    specify "updates the bell in the other tabs" do
      expect { request }.to have_broadcasted_turbo_stream_to(user, :notifications, action: :update, target: "notifications_count")
    end

    specify "of a comment" do
      create(:subscription, reply:, user:)
      event = deliver(:comment, reply:, user: another_user)

      get notification_path(event.notifications.first)

      expect(response).to redirect_to("/questions/#{question.id}")
    end

    specify "of another user" do
      notification.update!(recipient: another_user)

      is_expected.to have_http_status(:not_found)
    end
  end

  describe "DELETE /:id" do
    let(:request) { delete notification_path(notification) }

    specify "from the dropdown: updates the bell and the list in the response" do
      delete notification_path(notification), as: :turbo_stream

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("text/vnd.turbo-stream.html")
      expect(notification.reload.read_at).to be_present
    end

    specify do
      expect { request }.to change { notification.reload.read_at }.from(nil)
      is_expected.to redirect_to("/notifications")
      expect(response).to have_http_status(:see_other)
    end

    specify "updates the bell in the other tabs" do
      expect { request }.to have_broadcasted_turbo_stream_to(user, :notifications, action: :update, target: "notifications_count")
    end
  end

  describe "DELETE /" do
    let(:request) { delete notifications_path }

    specify "from the dropdown: updates the bell and the list in the response" do
      delete notifications_path, as: :turbo_stream

      expect(response).to have_http_status(:ok)
      expect(user.notifications.unread).to be_empty
    end

    specify do
      expect { request }.to change { user.notifications.unread.count }.from(1).to(0)
      is_expected.to redirect_to("/notifications")
    end

    specify "updates the bell in the other tabs" do
      expect { request }.to have_broadcasted_turbo_stream_to(user, :notifications, action: :update, target: "notifications_count")
    end
  end
end
