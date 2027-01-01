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
    WeeklyEditionMailer.with(admin: User.first, comments: WeeklyComment.includes(:user, post: [:user, :weekly_edition]).last(5)).comment_summary
  end
end
