class ProfilesController < ApplicationController
  before_action :load_followees, only: [:edit, :update]

  def edit
  end

  def update
    if current_user.update(profile_params)
      redirect_to edit_profile_path, notice: t(".updated")
    else
      render :edit, status: :unprocessable_content
    end
  end

  private

  def load_followees
    @followees = current_user.followees.with_attached_avatar.order(:name)
  end

  def profile_params
    params.expect(user: [:name, :nickname, :avatar, ui_settings: [:content_locale, :week_start, :ui_locale, :auto_translate_content, :time_zone]])
  end
end
