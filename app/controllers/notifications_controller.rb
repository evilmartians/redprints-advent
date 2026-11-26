class NotificationsController < ApplicationController
  def index
    @groups = current_user.notification_feed.groups
  end

  def show
    notification = current_user.notifications.find(params[:id])
    current_user.notification_feed.mark_as_read(notification)

    reactable = notification.record.reactable
    redirect_to question_path(reactable.question, anchor: helpers.dom_id(reactable))
  end

  def destroy
    notification = current_user.notifications.find(params[:id])
    current_user.notification_feed.mark_as_read(notification)

    redirect_to notifications_path, status: :see_other
  end

  def destroy_all
    current_user.notification_feed.mark_all_as_read

    redirect_to notifications_path, status: :see_other
  end
end
