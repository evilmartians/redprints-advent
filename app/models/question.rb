class Question < ApplicationRecord
  include Localizable

  has_many :replies, -> { order(created_at: :asc) }, dependent: :destroy
  has_many :latest_replies, -> { latest(3) }, class_name: "Reply", inverse_of: :question
  has_many :user_visits, dependent: :delete_all

  attribute :answered, :boolean
  attribute :seen, :boolean

  has_rich_text :body

  has_one_attached :cover do |attachable|
    attachable.variant :thumb, resize_to_limit: [256, 256]
    attachable.variant :large, resize_to_fit: [1024, 600]
  end

  translates :title, :body

  validates :title, :body, :publish_date, presence: true
  validates :publish_date, uniqueness: true
  validate :publish_date_must_be_in_december

  scope :december, -> { where(publish_date: AppConfig.advent_dates) }
  scope :active, -> { where(active: true) }
  scope :with_user_info, WithUserQuery
  scope :unvisited_by, ->(user, since:) { active.where(publish_date: since.to_date.next_day..).where.not(id: user.question_visits.select(:question_id)) }

  def visit!(user)
    user_visits.upsert({user_id: user.id, updated_at: Time.current}, unique_by: [:question_id, :user_id])
  end

  private

  def publish_date_must_be_in_december
    return unless publish_date

    if publish_date.year != AppConfig.advent_year
      errors.add(:publish_date, :not_in_advent_year, year: AppConfig.advent_year)
    elsif publish_date.month != 12
      errors.add(:publish_date, :not_in_december)
    elsif publish_date.day > AppConfig.advent_days
      errors.add(:publish_date, :after_advent, days: AppConfig.advent_days)
    end
  end
end
