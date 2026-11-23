class AdminController < ApplicationController
  before_action do
    raise ActionController::RoutingError.new("Not Found") unless true_user&.admin?
  end

  def impersonate
    if params[:id].blank?
      stop_impersonating_user
    else
      impersonate_user(User.find_signed(params[:id], purpose: :impersonate) || raise(ActiveRecord::RecordNotFound))
    end

    redirect_to root_path
  end
end
