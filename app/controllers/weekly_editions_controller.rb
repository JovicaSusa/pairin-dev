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
    @working_on = working_on(posts.map(&:user_id))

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

  # Each poster's newest switched-on search, for a "Working on" line that gives
  # their post context. Signed-in members can see these searches anyway.
  def working_on(user_ids)
    PairRequest.switched_on.where(user_id: user_ids).order(created_at: :desc)
      .pluck(:user_id, :subject).each_with_object({}) { |(user_id, subject), map| map[user_id] ||= subject }
  end

  def post_props(post)
    {
      id: post.id,
      firstName: post.user.public_name,
      workingOn: @working_on[post.user_id]&.truncate(80),
      learned: post.learned,
      hard: post.hard,
      # Until comments exist, every post with a hard part is waiting for one.
      needsReply: post.hard.present?,
      own: post.user_id == current_user.id
    }
  end
end
