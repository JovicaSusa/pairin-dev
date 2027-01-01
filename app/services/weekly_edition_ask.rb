# Sends the Friday "Learned & hard parts" ask: "What did you learn this week,
# and what was hard?" People reply by email. Each person is marked as their
# email is queued, so a second run the same week only reaches whoever it missed.
class WeeklyEditionAsk
  # Long enough to cover a re-run over the weekend, short enough for next Friday.
  RESEND_AFTER = 5.days

  # Everyone the weekly emails go to: the Friday ask and the Monday edition.
  def self.audience
    User
      .where.not(confirmed_at: nil)
      .where(suspended_at: nil, announcements_opted_out_at: nil, weekly_opted_out_at: nil)
      .where.not(id: User.minors.select(:id))
  end

  def recipients
    self.class.audience.where("weekly_ask_sent_at IS NULL OR weekly_ask_sent_at < ?", RESEND_AFTER.ago)
  end

  def sent_this_week_count
    User.where(weekly_ask_sent_at: RESEND_AFTER.ago..).count
  end

  def send_all(limit: nil)
    recipients.limit(limit).find_each do |user|
      WeeklyEditionMailer.with(user:).ask.deliver_later
      user.update_columns(weekly_ask_sent_at: Time.current)
    end
  end
end
