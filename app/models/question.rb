class Question < ApplicationRecord
  include Localizable

  translates :title, :body

  has_one_attached :cover

  has_many :replies, dependent: :destroy
  has_many :latest_replies, -> { order(created_at: :desc).limit(3) }, class_name: "Reply", inverse_of: :question

  validates :title, :body, :publish_date, presence: true
  validates :publish_date, uniqueness: true
  validate :publish_date_must_be_in_december

  private

  def publish_date_must_be_in_december
    return unless publish_date

    errors.add(:publish_date, :not_in_december) unless publish_date.month == 12
  end
end
