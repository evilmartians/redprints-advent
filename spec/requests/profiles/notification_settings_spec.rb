require "rails_helper"

describe "/profile/notification_settings" do
  describe "PATCH /" do
    let(:form_params) { {no_questions: "1", no_reactions: "0"} }
    let(:params) { {notification_settings: form_params} }

    let(:request) { patch profile_notification_settings_path, params: }

    specify do
      is_expected.to redirect_to("/profile/edit")

      expect(user.reload.notification_settings).to be_no_questions
      expect(user.notification_settings).not_to be_no_reactions
    end

    specify "turns on comment emails" do
      form_params[:comment_emails] = "1"

      request

      expect(user.reload.notification_settings).to be_comment_emails
    end

    specify "turns everything back on" do
      user.update!(notification_bits: User::NotificationSettings::NO_QUESTIONS | User::NotificationSettings::NO_REACTIONS)
      form_params[:no_questions] = "0"

      expect { request }.to change { user.reload.notification_bits }.to(0)
    end
  end
end
