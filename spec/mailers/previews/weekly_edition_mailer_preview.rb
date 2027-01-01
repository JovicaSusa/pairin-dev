# Preview at /rails/mailers/weekly_edition_mailer
class WeeklyEditionMailerPreview < ActionMailer::Preview
  def ask
    WeeklyEditionMailer.with(user: User.first).ask
  end
end
