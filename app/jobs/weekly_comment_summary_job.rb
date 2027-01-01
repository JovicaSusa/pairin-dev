# Once a day, tells admins about new replies in "Learned & hard parts", so
# anything unpleasant gets seen even if nobody reports it. Sends nothing on
# days without new replies.
class WeeklyCommentSummaryJob < ApplicationJob
  queue_as :default

  def perform(since: 24.hours.ago)
    comments = WeeklyComment.where(created_at: since..).includes(:user, post: [:user, :weekly_edition]).order(:created_at).to_a
    return if comments.empty?

    User.where(admin: true).find_each do |admin|
      WeeklyEditionMailer.with(admin:, comments:).comment_summary.deliver_later
    end
  end
end
