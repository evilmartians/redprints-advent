require "rails_helper"

describe "/reactions" do
  let_it_be(:question) { create(:question) }
  let_it_be(:reply) { create(:reply, question:) }

  describe "POST /replies/:reply_id/reactions" do
    let(:form_params) { {kind: "heart"} }
    let(:params) { {reaction: form_params} }

    let(:request) { post reply_reactions_path(reply), params:, headers: {"Accept" => Mime[:turbo_stream].to_s} }

    specify do
      expect { request }.to change(reply.reactions.where(user:, kind: "heart"), :count).by(1)
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq(Mime[:turbo_stream])
    end

    specify "updates the reactions of the other viewers of the question" do
      expect { request }.to have_broadcasted_turbo_stream_to(question, :live, action: :herb_state, target: "reaction_heart_reply_#{reply.id}")
        .and have_broadcasted_turbo_stream_to(question, :live, action: :update, target: "who_heart_reply_#{reply.id}")
    end

    specify "notifies the author" do
      expect { request }.to change(reply.user.notifications, :count).by(1)
    end

    specify "when the author turned off reaction notifications" do
      reply.user.update!(notification_bits: User::NotificationSettings::NO_REACTIONS)

      expect { request }.not_to change(Noticed::Notification, :count)
    end

    specify "with own reply" do
      reply.update!(user:)

      expect { request }.to not_change(Reaction, :count)
        .and not_have_broadcasted_to("#{question.to_gid_param}:live")
      is_expected.to have_http_status(:unprocessable_content)
    end

    context "when the question is not active" do
      before { question.update!(active: false) }

      specify do
        expect { request }.not_to change(Reaction, :count)
        is_expected.to have_http_status(:not_found)
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        Reaction.kinds.keys.cycle.take(n).each do |kind|
          create(:reaction, reactable: reply, kind:, user: create(:user, :with_avatar))
        end
      end

      specify do
        expect { post reply_reactions_path(reply), params:, headers: {"Accept" => Mime[:turbo_stream].to_s} }.to perform_constant_number_of_queries
      end
    end

    specify "with user-provided context" do
      params[:reactable] = "String"

      # Still uses "reply": routes defaults are merged after user params
      expect { request }.to change(reply.reactions, :count)
    end
  end

  describe "POST /comments/:comment_id/reactions" do
    let_it_be(:comment) { create(:comment, reply:) }

    let(:params) { {reaction: {kind: "bulb"}} }

    let(:request) { post comment_reactions_path(comment), params:, headers: {"Accept" => Mime[:turbo_stream].to_s} }

    specify do
      expect { request }.to change(comment.reactions.where(user:, kind: "bulb"), :count).by(1)
        .and have_broadcasted_turbo_stream_to(question, :live, action: :herb_state, target: "reaction_bulb_comment_#{comment.id}")
      is_expected.to have_http_status(:ok)
    end
  end

  describe "DELETE /reactions/:id" do
    let!(:reaction) { create(:reaction, reactable: reply, user:) }

    let(:request) { delete reaction_path(reaction), headers: {"Accept" => Mime[:turbo_stream].to_s} }

    specify do
      expect { request }.to change(Reaction, :count).by(-1)
        .and have_broadcasted_turbo_stream_to(question, :live, action: :herb_state, target: "reaction_like_reply_#{reply.id}")
        .and have_broadcasted_to("#{question.to_gid_param}:live").with(a_string_including(%(values="{&quot;reaction_count&quot;:0}")))
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq(Mime[:turbo_stream])
    end

    context "N+1", :n_plus_one do
      populate do |n|
        Reaction.kinds.keys.cycle.take(n).each do |kind|
          create(:reaction, reactable: reply, kind:, user: create(:user, :with_avatar))
        end
      end

      specify do
        expect { delete reaction_path(reaction), headers: {"Accept" => Mime[:turbo_stream].to_s} }.to perform_constant_number_of_queries
      end
    end

    context "when someone else's reaction" do
      let!(:reaction) { create(:reaction, reactable: reply) }

      specify do
        expect { request }.not_to change(Reaction, :count)
        is_expected.to have_http_status(:not_found)
      end
    end
  end
end
