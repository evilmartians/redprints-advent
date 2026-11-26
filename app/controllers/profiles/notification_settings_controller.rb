module Profiles
  class NotificationSettingsController < ApplicationController
    def update
      notification_bits = User::NotificationSettings.bits_from_hash(params.expect(notification_settings: [:no_questions, :no_reactions]))
      current_user.update!(notification_bits:)

      redirect_to edit_profile_path, notice: t(".updated")
    end
  end
end
