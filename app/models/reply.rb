class Reply < ApplicationRecord
  has_rich_text :body

  belongs_to :question, counter_cache: true
  belongs_to :user

  validates :body, presence: true
  validates :user_id, uniqueness: {scope: :question_id}
end
