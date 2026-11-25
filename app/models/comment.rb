class Comment < ApplicationRecord
  include Localizable

  belongs_to :reply, counter_cache: true
  belongs_to :user

  has_one :question, through: :reply
  has_many :reactions, as: :reactable, dependent: :delete_all

  has_rich_text :body

  translates :body

  validates :body, presence: true
end
