# One person's reply in a weekly edition: what they learned and what was hard.
# Either part can be empty, not both.
class WeeklyPost < ApplicationRecord
  MAX_LENGTH = 500

  belongs_to :weekly_edition
  belongs_to :user

  normalizes :learned, :hard, with: ->(text) { text.strip.presence }

  validates :learned, :hard, length: { maximum: MAX_LENGTH }
  validates :user_id, uniqueness: { scope: :weekly_edition_id }
  validate :learned_or_hard

  private

  def learned_or_hard
    errors.add(:base, "Add what they learned, what was hard, or both") if learned.blank? && hard.blank?
  end
end
