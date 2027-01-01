# Once a day, tells admins about new replies in "Learned & hard parts", so
# anything unpleasant gets seen even if nobody reports it. Sends nothing on
# days without new replies.
class WeeklyCommentSummaryJob < ApplicationJob
  queue_as :default

  def perform(since: 24.hours.ago)
    comment_ids = WeeklyComment.where(created_at: since..).order(:created_at).ids
    return if comment_ids.empty?

    # Ids, not records, so a reply deleted before the email goes out is left out
    # instead of failing the email.
    User.where(admin: true).find_each do |admin|
      WeeklyEditionMailer.with(admin:, comment_ids:).comment_summary.deliver_later
    end
  end
end
