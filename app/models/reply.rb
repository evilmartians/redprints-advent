class Reply < ApplicationRecord
  include Localizable

  belongs_to :question, counter_cache: true
  belongs_to :user

  has_many :reactions, as: :reactable, dependent: :delete_all
  has_many :comments, -> { order(created_at: :asc) }, dependent: :destroy

  has_rich_text :body

  translates :body

  scope :latest, LatestQuery
  scope :active, -> { joins(:question).merge(Question.active) }

  validates :body, presence: true
  validates :user_id, uniqueness: {scope: :question_id}

  after_create do
    question.touch(:last_reply_at)
    question.visit!(user)
  end

  after_destroy unless: :destroyed_by_association do
    question.update!(last_reply_at: question.replies.maximum(:created_at))
  end
end
