class User < ApplicationRecord
  has_secure_token :auth_token

  has_many :replies, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :question_visits, class_name: "Question::UserVisit", dependent: :delete_all
  has_many :reactions, dependent: :delete_all
  has_many :reply_subscriptions, class_name: "Reply::Subscription", dependent: :delete_all
  has_many :notifications, as: :recipient, dependent: :destroy, class_name: "Noticed::Notification"
  has_many :oauth_providers, dependent: :delete_all

  has_one_attached :avatar do |attachable|
    attachable.variant :thumb, resize_to_fill: [128, 128]
  end

  attribute :ui_settings, User::UISettings.to_type

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :email, uniqueness: true
  validates :ui_settings, store_model: {merge_errors: true}

  def notification_feed = NotificationFeed.new(self)

  def notification_settings = NotificationSettings.new(notification_bits)
end
