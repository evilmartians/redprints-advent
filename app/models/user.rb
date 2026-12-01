class User < ApplicationRecord
  include ActionText::Attachable

  MENTION_CONTENT_TYPE = "application/vnd.actiontext.mention"

  has_secure_token :auth_token

  has_many :replies, dependent: :destroy
  has_many :comments, dependent: :destroy
  has_many :question_visits, class_name: "Question::UserVisit", dependent: :delete_all
  has_many :reactions, dependent: :delete_all
  has_many :reply_subscriptions, class_name: "Reply::Subscription", dependent: :delete_all
  has_many :notifications, as: :recipient, dependent: :destroy, class_name: "Noticed::Notification"
  has_many :oauth_providers, dependent: :delete_all
  has_many :follows, class_name: "User::Follow", foreign_key: :follower_id, inverse_of: :follower, dependent: :delete_all
  has_many :followees, through: :follows
  has_many :reverse_follows, class_name: "User::Follow", foreign_key: :followee_id, inverse_of: :followee, dependent: :delete_all
  has_many :followers, through: :reverse_follows

  has_one_attached :avatar do |attachable|
    attachable.variant :thumb, resize_to_fill: [128, 128]
  end

  attribute :ui_settings, User::UISettings.to_type

  normalizes :email, with: -> { it.strip.downcase }
  normalizes :nickname, with: -> { it.strip.downcase }

  before_validation :assign_available_nickname, on: :create

  validates :name, :email, :nickname, presence: true
  validates :email, :nickname, uniqueness: true
  validates :nickname, format: {with: /\A[a-z0-9_-]+\z/}, length: {maximum: 30}
  validates :ui_settings, store_model: {merge_errors: true}

  def notification_feed = NotificationFeed.new(self)

  def notification_settings = NotificationSettings.new(notification_bits)

  def attachable_content_type = MENTION_CONTENT_TYPE

  def to_attachable_partial_path = "users/mention"

  def to_editor_content_attachment_partial_path = "users/mention_editor"

  private

  def assign_available_nickname
    self.nickname = (nickname.presence || email.to_s.split("@").first).to_s.parameterize(separator: "_").presence || "user"
    self.nickname += SecureRandom.random_number(1000..9999).to_s if User.exists?(nickname:)
  end
end
