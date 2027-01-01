# Preview at /rails/mailers/weekly_edition_mailer
class WeeklyEditionMailerPreview < ActionMailer::Preview
  def ask
    WeeklyEditionMailer.with(user: User.first).ask
  end

  def edition
    edition = WeeklyEdition.published.order(:number).last || WeeklyEdition.order(:number).last
    WeeklyEditionMailer.with(user: User.first, edition:).edition
  end

  def comment_summary
    WeeklyEditionMailer.with(admin: User.first, comment_ids: WeeklyComment.last(5).map(&:id)).comment_summary
  end

  def replies_digest
    comment = WeeklyComment.last
    WeeklyEditionMailer.with(user: comment.post.user, comment_ids: WeeklyComment.last(5).map(&:id)).replies_digest
  end
end
