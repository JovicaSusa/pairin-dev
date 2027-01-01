# Shared by the "Learned & hard parts" pages: signed-in adults only, published
# editions only, and nothing from people the viewer has blocked or been blocked by.
module WeeklyEditionAccess
  extend ActiveSupport::Concern

  included do
    include Authenticated

    before_action :require_adult
  end

  private

  def require_adult
    raise ActiveRecord::RecordNotFound unless current_user.adult?
  end

  def published_edition(number)
    WeeklyEdition.published.find_by!(number:)
  end

  def visible_post(edition, id)
    edition.posts.visible_to(current_user).find(id)
  end

  # Admins can remove anything; everyone else only what they wrote.
  def removable(records)
    current_user.admin? ? records : records.where(user: current_user)
  end

  # Emails the report to the founder, who acts by hand. Nobody else is told.
  def send_report(post:, comment: nil)
    reason = params[:reason].to_s.strip.first(WeeklyComment::MAX_LENGTH)
    back = weekly_edition_path(post.weekly_edition, anchor: "post-#{post.id}")
    return redirect_to(back, inertia: { errors: { report: "Please say what's wrong" } }) if reason.empty?

    ReportMailer.with(reporter: current_user, reason:, post:, comment:).weekly_report.deliver_later
    redirect_to back, notice: "Thanks for telling us. We'll look into it."
  end
end
