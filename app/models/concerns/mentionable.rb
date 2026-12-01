module Mentionable
  extend ActiveSupport::Concern

  def mentionees = body&.body&.attachables.to_a.grep(User).uniq
end
