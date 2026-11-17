class User < ApplicationRecord
  has_many :replies, dependent: :destroy

  normalizes :email, with: -> { it.strip.downcase }

  validates :name, :email, presence: true
  validates :email, uniqueness: true
end
