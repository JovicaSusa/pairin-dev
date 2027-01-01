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
    @comments = WeeklyComment.where(id: params[:comment_ids]).includes(:user, post: [:user, :weekly_edition]).order(:created_at).to_a
    return if @comments.empty?

    count = @comments.size == 1 ? "1 new reply" : "#{@comments.size} new replies"
    mail(to: params[:admin].email, subject: "Learned & hard parts: #{count} in the last day")
  end

  # The daily digest of new replies on someone's post, or on posts they replied
  # to. Skips replies deleted since, or by people now in a block with them.
  def replies_digest
    @user = params[:user]
    @first_name = @user.name.to_s.split.first
    comments = WeeklyComment.where(id: params[:comment_ids]).visible_to(@user)
      .includes(:user, post: [:user, :weekly_edition]).order(:created_at).to_a
    return if comments.empty?

    @groups = comments.group_by(&:post)
    allow_unsubscribe(@user, "replies")
    count = comments.size == 1 ? "1 new reply" : "#{comments.size} new replies"
    mail(to: @user.email, subject: "#{count} in Learned & hard parts")
  end
end
