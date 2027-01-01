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

  def publish!
    update!(published_at: Time.current) unless published?
  end

  def to_param = number.to_s
end
