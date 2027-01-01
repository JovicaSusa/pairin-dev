# At 16:00 UTC, emails each person the day's new replies in "Learned & hard
# parts" on their post or on posts they replied to. Nothing on quiet days, and
# never about their own replies.
class WeeklyRepliesDigestJob < ApplicationJob
  queue_as :default

  def perform(since: 24.hours.ago)
    comments = WeeklyComment.where(created_at: since..).includes(:user, post: :comments).order(:created_at)
    by_recipient = Hash.new { |hash, id| hash[id] = [] }
    comments.each do |comment|
      comment.recipient_ids.each { |id| by_recipient[id] << comment.id }
    end
    return if by_recipient.empty?

    WeeklyEditionAsk.audience.where(replies_opted_out_at: nil, id: by_recipient.keys).find_each do |user|
      WeeklyEditionMailer.with(user:, comment_ids: by_recipient[user.id]).replies_digest.deliver_later
    end
  end
end
