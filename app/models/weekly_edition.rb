# One week of "Learned & hard parts" (docs/learned-and-hard-parts.md): the
# founder enters people's emailed replies as posts, then publishes it on Monday.
class WeeklyEdition < ApplicationRecord
  has_many :posts, class_name: "WeeklyPost", dependent: :destroy

  validates :number, presence: true, uniqueness: true, numericality: { only_integer: true, greater_than: 0 }

  scope :published, -> { where.not(published_at: nil) }

  def self.start_next!
    create!(number: (maximum(:number) || 0) + 1)
  end

  def title = "Week #{number} · Learned & hard parts"

  def published? = published_at.present?

  # Makes it visible and sends the Monday email, once.
  def publish!
    return if published?

    update!(published_at: Time.current)
    WeeklyEditionEmailJob.perform_later(self)
  end

  # Up to three posts for the Monday email, those with a hard part first,
  # leaving out anyone the reader has blocked or been blocked by.
  def highlights_for(user, limit: 3)
    posts.visible_to(user).includes(:user).order(Arel.sql("hard IS NULL"), :created_at).limit(limit)
  end

  # True only for the first caller, so two runs can't both send the email.
  def claim_email!
    self.class.where(id:, emailed_at: nil).update_all(emailed_at: Time.current) == 1
  end

  def to_param = number.to_s
end
