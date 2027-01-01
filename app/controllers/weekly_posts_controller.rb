# A member deleting their own post from a published edition (admins can delete
# any), and reporting someone else's.
class WeeklyPostsController < ApplicationController
  include WeeklyEditionAccess

  def destroy
    edition = published_edition(params[:weekly_edition_id])
    post = removable(edition.posts).find(params[:id])
    post.destroy!

    notice = post.user_id == current_user.id ? "Your post is deleted." : "#{post.user.public_name}'s post is deleted."
    redirect_to weekly_edition_path(edition), notice:
  end

  def report
    send_report(post: visible_post(published_edition(params[:weekly_edition_id]), params[:id]))
  end
end
