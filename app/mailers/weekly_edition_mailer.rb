# "Learned & hard parts" (docs/learned-and-hard-parts.md): the Friday ask, and
# later the Monday edition. Replies go to the founder, who puts them in the edition.
class WeeklyEditionMailer < ApplicationMailer
  include Unsubscribable

  REPLY_TO = "hello@pairin.dev".freeze

  layout false

  def ask
    @user = params[:user]
    @first_name = @user.name.to_s.split.first
    allow_unsubscribe(@user, "weekly")

    mail(to: @user.email, reply_to: REPLY_TO, subject: "What did you learn this week, and what was hard?")
  end

  def edition
    @user = params[:user]
    @edition = params[:edition]
    @first_name = @user.name.to_s.split.first
    @highlights = @edition.highlights_for(@user).to_a
    @count = @edition.posts.visible_to(@user).count
    return if @highlights.empty?

    allow_unsubscribe(@user, "weekly")
    people = @count == 1 ? "1 person" : "#{@count} people"
    mail(to: @user.email, reply_to: REPLY_TO, subject: "Week #{@edition.number}: what #{people} learned and found hard")
  end

  # For admins: the last day's new replies, to keep an eye on tone.
  def comment_summary
    @comments = params[:comments]
    count = @comments.size == 1 ? "1 new reply" : "#{@comments.size} new replies"
    mail(to: params[:admin].email, subject: "Learned & hard parts: #{count} in the last day")
  end
end
