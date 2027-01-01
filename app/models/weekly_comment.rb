# A reply to someone's post in a "Learned & hard parts" edition. Plain text,
# flat (no threads). Its author can delete it but not edit it.
class WeeklyComment < ApplicationRecord
  MAX_LENGTH = 1_000

  belongs_to :post, class_name: "WeeklyPost", foreign_key: :weekly_post_id, inverse_of: :comments
  belongs_to :user

  normalizes :body, with: ->(text) { text.strip }

  validates :body, presence: true, length: { maximum: MAX_LENGTH }

  # People the viewer hasn't blocked and who haven't blocked them.
  scope :visible_to, ->(user) { where.not(user_id: user.blocked_user_ids) }

  # Who to tell about this reply: the poster and everyone who replied to the
  # post before it, but never its author or anyone in a block with them.
  def recipient_ids
    earlier = post.comments.select { |comment| comment.created_at < created_at }.map(&:user_id)
    ([post.user_id] + earlier).uniq - [user_id] - user.blocked_user_ids
  end
end
