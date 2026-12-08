class Reply < ApplicationRecord
  include Editable
  include Mentionable
  include Localizable

  belongs_to :question, counter_cache: true
  belongs_to :user

  has_many :reactions, as: :reactable, dependent: :destroy
  has_many :comments, -> { order(created_at: :asc, id: :asc) }, dependent: :destroy
  has_many :commenters, through: :comments, source: :user
  has_many :subscriptions, dependent: :delete_all
  has_many :noticed_events, as: :record, dependent: :destroy, class_name: "Noticed::Event"
  has_many :notifications, through: :noticed_events, class_name: "Noticed::Notification"

  has_rich_text :body

  translates :body

  scope :latest, LatestQuery
  scope :missed_from_followees, MissedFromFolloweesQuery
  scope :active, -> { joins(:question).merge(Question.active) }

  validates :body, presence: true

  def subscribe(*users, force: false)
    rows = users.uniq.map { {user_id: it.id, active: true} }
    return if rows.empty?

    if force
      subscriptions.upsert_all(rows, unique_by: %i[reply_id user_id])
    else
      subscriptions.insert_all(rows, unique_by: %i[reply_id user_id])
    end
  end

  def latest_commenters(limit = 3) = commenters.to_a.reverse.uniq.first(limit).reverse

  def unsubscribe(user) = subscriptions.upsert({user_id: user.id, active: false}, unique_by: %i[reply_id user_id])
  validates :user_id, uniqueness: {scope: :question_id}

  after_create do
    question.touch(:last_reply_at)
    question.visit!(user)
  end

  after_destroy unless: :destroyed_by_association do
    question.update!(last_reply_at: question.replies.maximum(:created_at))
  end
end
