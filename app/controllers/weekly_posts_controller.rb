# A member deleting their own post from a published edition. It goes for
# everyone, with its comments.
class WeeklyPostsController < ApplicationController
  include WeeklyEditionAccess

  def destroy
    edition = published_edition(params[:weekly_edition_id])
    edition.posts.where(user: current_user).find(params[:id]).destroy!

    redirect_to weekly_edition_path(edition), notice: "Your post is deleted."
  end
end
