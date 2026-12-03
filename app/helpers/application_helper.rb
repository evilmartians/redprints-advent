module ApplicationHelper
  def maintenance? = Rails.env.maintenance?
end
