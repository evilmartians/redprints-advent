require "rails_helper"

describe "/replies" do
  let_it_be(:question) { create(:question) }

  describe "POST /questions/:question_id/replies" do
    let(:form_params) { {body: "Sounds <b>good!</b>"} }
    let(:params) { {reply: form_params} }

    let(:request) { post question_replies_path(question), params: }

    specify do
      expect { subject }.to change(question.replies, :count).by(1)
        .and change(user.replies, :count).by(1)
        .and change(user.reply_subscriptions, :count).by(1)
      is_expected.to redirect_to("/questions/#{question.id}")
    end

    specify "without body" do
      form_params[:body] = ""

      expect { subject }.not_to change(Reply, :count)
      is_expected.to have_http_status(:unprocessable_content)
      expect(response.media_type).to eq(Mime[:turbo_stream])
      expect(response.body).to include('target="form_container_reply"', "Body can&#39;t be blank")
    end
  end

  describe "PATCH /replies/:id" do
    let(:reply) { create(:reply, question:, user:, body: "<p>Old</p>") }
    let(:form_params) { {body: "<p>New</p>"} }
    let(:params) { {reply: form_params} }

    let(:request) { patch reply_path(reply), params: }

    specify do
      is_expected.to redirect_to("/questions/#{question.id}")
      expect(reply.reload.body.to_plain_text).to eq "New"
    end

    specify "without body" do
      form_params[:body] = ""

      is_expected.to have_http_status(:unprocessable_content)
      expect(reply.reload.body.to_plain_text).to eq "Old"
    end

    specify "with a new mention" do
      bob = create(:user)
      form_params[:body] = "<p>New, #{mention(bob)}</p>"

      expect { request }.to change(bob.notifications.where(type: "MentionNotifier::Notification"), :count).by(1)
        .and change(reply.subscriptions.where(user: bob), :count).by(1)
    end

    context "when someone else's reply" do
      let(:reply) { create(:reply, question:) }

      specify do
        expect { subject }.not_to change { reply.reload.body.to_plain_text }
        is_expected.to have_http_status(:not_found)
      end
    end
  end

  describe "DELETE /replies/:id" do
    let!(:reply) { create(:reply, question:, user:) }

    let(:request) { delete reply_path(reply) }

    specify do
      expect { subject }.to change(Reply, :count).by(-1)
      is_expected.to redirect_to("/questions/#{question.id}")
    end

    context "when someone else's reply" do
      let!(:reply) { create(:reply, question:) }

      specify do
        expect { subject }.not_to change(Reply, :count)
        is_expected.to have_http_status(:not_found)
      end
    end
  end
end
