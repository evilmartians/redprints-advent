class NotificationsController < ApplicationController
  def index
    @groups = current_user.notification_feed.groups
  end

  def show
    notification = current_user.notifications.find(params[:id])
    current_user.notification_feed.mark_as_read(notification)
    broadcast_update_to_others

    redirect_to question_path(notification.question)
  end

  def destroy
    notification = current_user.notifications.find(params[:id])
    current_user.notification_feed.mark_as_read(notification)
    broadcast_update_to_others

    respond_with_update
  end

  def destroy_all
    current_user.notification_feed.mark_all_as_read
    broadcast_update_to_others

    respond_with_update
  end

  private

  def broadcast_update_to_others
    AnyCable::Rails.broadcasting_to_others do
      Turbo::StreamsChannel.broadcast_render_to(current_user, :notifications, partial: "notifications/update", locals: {count: current_user.notification_feed.count})
    end
  end

  def respond_with_update
    respond_to do |format|
      format.turbo_stream do
        @count = current_user.notification_feed.count
        @groups = current_user.notification_feed.groups
        render :read
      end
      format.html { redirect_to notifications_path, status: :see_other }
    end
  end
end
