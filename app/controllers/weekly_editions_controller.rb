# "Learned & hard parts" (docs/learned-and-hard-parts.md): published weekly
# editions of what people learned and found hard. Signed-in adults only.
class WeeklyEditionsController < ApplicationController
  include Authenticated

  before_action :require_adult

  def index
    editions = WeeklyEdition.published.order(number: :desc)
    counts = WeeklyPost.where(weekly_edition: editions).visible_to(current_user).group(:weekly_edition_id).count

    render inertia: "WeeklyEditions/Index", props: {
      editions: editions.map { |edition| { number: edition.number, title: edition.title, publishedAt: edition.published_at, postsCount: counts[edition.id] || 0 } }
    }
  end

  def show
    edition = WeeklyEdition.published.find_by!(number: params[:id])
    posts = edition.posts.visible_to(current_user).includes(:user).order(:created_at)

    render inertia: "WeeklyEditions/Show", props: {
      edition: { number: edition.number, title: edition.title, publishedAt: edition.published_at },
      posts: posts.map { |post| post_props(post) },
      newer: WeeklyEdition.published.where("number > ?", edition.number).minimum(:number),
      older: WeeklyEdition.published.where(number: ...edition.number).maximum(:number)
    }
  end

  private

  def require_adult
    raise ActiveRecord::RecordNotFound unless current_user.adult?
  end

  def post_props(post)
    {
      id: post.id,
      firstName: post.user.public_name,
      learned: post.learned,
      hard: post.hard,
      # Until comments exist, every post with a hard part is waiting for one.
      needsReply: post.hard.present?,
      own: post.user_id == current_user.id
    }
  end
end
