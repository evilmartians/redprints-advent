require "rails_helper"

describe "/comments" do
  let_it_be(:question) { create(:question) }
  let_it_be(:reply) { create(:reply, question:) }

  describe "POST /replies/:reply_id/comments" do
    let(:form_params) { {body: "Nice <b>desk!</b>"} }
    let(:params) { {comment: form_params} }

    let(:request) { post reply_comments_path(reply), params: }

    specify do
      expect { request }.to change(reply.comments.where(user:), :count).by(1)
        .and change(reply.subscriptions.where(user:), :count).by(1)
      is_expected.to redirect_to("/questions/#{question.id}")
    end

    specify "without body" do
      form_params[:body] = ""

      expect { request }.not_to change(Comment, :count)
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

    let(:request) { patch comment_path(comment), params: }

    specify do
      is_expected.to redirect_to("/questions/#{question.id}")
    end

    specify "without body" do
      form_params[:body] = ""

      is_expected.to have_http_status(:unprocessable_content)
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

    let(:request) { delete comment_path(comment) }

    specify do
      expect { request }.to change(Comment, :count).by(-1)
      is_expected.to redirect_to("/questions/#{question.id}")
      expect(response).to have_http_status(:see_other)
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
