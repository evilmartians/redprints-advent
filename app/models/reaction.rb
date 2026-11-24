class Reaction < ApplicationRecord
  belongs_to :user
  belongs_to :reactable, polymorphic: true

  enum :kind, %w[like heart laugh bulb confetti robot].index_by(&:itself), validate: true

  validates :user_id, uniqueness: {scope: %i[reactable_type reactable_id kind]}
  validate :prevent_own_reactable

  private

  def prevent_own_reactable
    errors.add(:base, :own_reactable) if reactable && reactable.user_id == user_id
  end
end
