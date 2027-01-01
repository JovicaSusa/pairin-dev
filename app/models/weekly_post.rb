# One person's reply in a weekly edition: what they learned and what was hard.
# Either part can be empty, not both.
class WeeklyPost < ApplicationRecord
  MAX_LENGTH = 500

  belongs_to :weekly_edition
  belongs_to :user
  has_many :comments, class_name: "WeeklyComment", foreign_key: :weekly_post_id, inverse_of: :post, dependent: :destroy

  normalizes :learned, :hard, with: ->(text) { text.strip.presence }

  validates :learned, :hard, length: { maximum: MAX_LENGTH }
  validates :user_id, uniqueness: { scope: :weekly_edition_id }
  validate :learned_or_hard
  validate :not_under_18

  # People the viewer hasn't blocked and who haven't blocked them.
  scope :visible_to, ->(user) { where.not(user_id: user.blocked_user_ids) }

  private

  # Editions are for adults only, so an under-18's reply never goes in one.
  def not_under_18
    errors.add(:user_id, :minor, message: "is under 18") if user&.minor?
  end

  def learned_or_hard
    errors.add(:base, "Add what they learned, what was hard, or both") if learned.blank? && hard.blank?
  end
end
