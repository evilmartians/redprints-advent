class Reply::Subscription < ApplicationRecord
  belongs_to :reply
  belongs_to :user

  scope :active, -> { where(active: true) }

  validates :user_id, uniqueness: {scope: :reply_id}
end
