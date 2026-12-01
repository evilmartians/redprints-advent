require "rails_helper"

describe "/comments" do
  let_it_be(:question) { create(:question) }
  let_it_be(:reply) { create(:reply, question:) }

  describe "GET /replies/:reply_id/comments" do
    let(:request) { get reply_comments_path(reply) }

    specify do
      create(:comment, reply:)

      is_expected.to have_http_status(:ok)
    end

    context "when the question is not active" do
      before { question.update!(active: false) }

      specify do
        is_expected.to have_http_status(:not_found)
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:comment, n, reply:, user: create(:user, :with_avatar)).each do |comment|
          create(:reaction, reactable: comment, user: create(:user, :with_avatar))
        end
      end

      specify do
        expect { get reply_comments_path(reply) }.to perform_constant_number_of_queries
      end
    end
  end

  describe "POST /replies/:reply_id/comments" do
    let(:form_params) { {body: "Nice <b>desk!</b>"} }
    let(:params) { {comment: form_params} }

    let(:request) { post reply_comments_path(reply), params:, headers: {"Accept" => Mime[:turbo_stream].to_s} }

    specify do
      expect { request }.to change(reply.comments.where(user:), :count).by(1)
        .and change(reply.subscriptions.where(user:), :count).by(1)
        .and have_broadcasted_turbo_stream_to(reply, :comments, action: :refresh_frame, target: "comments_reply_#{reply.id}")
        .and have_broadcasted_turbo_stream_to(question, :live, action: :update, target: "comments_label_reply_#{reply.id}")
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq(Mime[:turbo_stream])
    end

    specify "without body" do
      form_params[:body] = ""

      expect { request }.to not_change(Comment, :count)
        .and not_have_broadcasted_to("#{reply.to_gid_param}:comments")
      is_expected.to have_http_status(:unprocessable_content)
    end

    context "when the question is not active" do
      before { question.update!(active: false) }

      specify do
        expect { request }.not_to change(Comment, :count)
        is_expected.to have_http_status(:not_found)
      end
    end
  end

  describe "PATCH /comments/:id" do
    let(:comment) { create(:comment, reply:, user:, body: "<p>Old</p>") }
    let(:form_params) { {body: "<p>New</p>"} }
    let(:params) { {comment: form_params} }

    let(:request) { patch comment_path(comment), params:, headers: {"Accept" => Mime[:turbo_stream].to_s} }

    specify do
      expect { request }.to change { comment.reload.body.to_plain_text }.to("New")
        .and have_broadcasted_turbo_stream_to(reply, :comments, action: :refresh_frame, target: "comments_reply_#{reply.id}")
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq(Mime[:turbo_stream])
    end

    specify "without body" do
      form_params[:body] = ""

      expect { request }.not_to have_broadcasted_to("#{reply.to_gid_param}:comments")
      is_expected.to have_http_status(:unprocessable_content)
    end

    specify "with a new mention" do
      bob = create(:user)
      form_params[:body] = "<p>New, #{mention(bob)}</p>"

      expect { request }.to change(bob.notifications.where(type: "MentionNotifier::Notification"), :count).by(1)
        .and change(reply.subscriptions.where(user: bob), :count).by(1)
    end

    context "when someone else's comment" do
      let(:comment) { create(:comment, reply:) }

      specify do
        expect { subject }.not_to change { comment.reload.body.to_plain_text }
        is_expected.to have_http_status(:not_found)
      end
    end
  end

  describe "DELETE /comments/:id" do
    let!(:comment) { create(:comment, reply:, user:) }

    let(:request) { delete comment_path(comment), headers: {"Accept" => Mime[:turbo_stream].to_s} }

    specify do
      expect { request }.to change(Comment, :count).by(-1)
        .and have_broadcasted_turbo_stream_to(reply, :comments, action: :refresh_frame, target: "comments_reply_#{reply.id}")
        .and have_broadcasted_turbo_stream_to(question, :live, action: :update, target: "comments_label_reply_#{reply.id}")
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq(Mime[:turbo_stream])
    end

    context "when someone else's comment" do
      let!(:comment) { create(:comment, reply:) }

      specify do
        expect { request }.not_to change(Comment, :count)
        is_expected.to have_http_status(:not_found)
      end
    end
  end
end
