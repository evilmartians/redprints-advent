class Reply < ApplicationRecord
  include Localizable

  belongs_to :question, counter_cache: true
  belongs_to :user

  has_rich_text :body

  translates :body

  validates :body, presence: true
  validates :user_id, uniqueness: {scope: :question_id}
end
