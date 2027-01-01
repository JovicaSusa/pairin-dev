# Replies to posts in a published "Learned & hard parts" edition.
class WeeklyCommentsController < ApplicationController
  include WeeklyEditionAccess

  def create
    edition = published_edition(params[:weekly_edition_id])
    post = visible_post(edition, params[:post_id])
    comment = post.comments.new(user: current_user, body: params[:body].to_s)

    if comment.save
      redirect_to weekly_edition_path(edition, anchor: "post-#{post.id}")
    else
      redirect_to weekly_edition_path(edition, anchor: "post-#{post.id}"), inertia: { errors: { "comment_#{post.id}" => comment.errors.full_messages.first } }
    end
  end

  def destroy
    edition = published_edition(params[:weekly_edition_id])
    post = visible_post(edition, params[:post_id])
    post.comments.where(user: current_user).find(params[:id]).destroy!

    redirect_to weekly_edition_path(edition, anchor: "post-#{post.id}")
  end
end
