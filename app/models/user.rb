class User < ApplicationRecord
  has_many :replies, dependent: :destroy

  attribute :ui_settings, User::UISettings.to_type

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :email, uniqueness: true
  validates :ui_settings, store_model: {merge_errors: true}
end
