class Comment < ApplicationRecord
  include Editable
  include Mentionable
  include Localizable

  belongs_to :reply, counter_cache: true
  belongs_to :user

  has_one :question, through: :reply
  has_many :reactions, as: :reactable, dependent: :delete_all

  has_many :noticed_events, as: :record, dependent: :destroy, class_name: "Noticed::Event"
  has_many :notifications, through: :noticed_events, class_name: "Noticed::Notification"

  has_rich_text :body

  translates :body

  validates :body, presence: true
end
