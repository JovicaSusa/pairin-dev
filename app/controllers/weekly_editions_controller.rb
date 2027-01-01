# "Learned & hard parts" (docs/learned-and-hard-parts.md): published weekly
# editions of what people learned and found hard. Signed-in adults only.
class WeeklyEditionsController < ApplicationController
  include WeeklyEditionAccess

  def index
    editions = WeeklyEdition.published.order(number: :desc)
    counts = WeeklyPost.where(weekly_edition: editions).visible_to(current_user).group(:weekly_edition_id).count

    render inertia: "WeeklyEditions/Index", props: {
      editions: editions.map { |edition| { number: edition.number, title: edition.title, publishedAt: edition.published_at, postsCount: counts[edition.id] || 0 } }
    }
  end

  def show
    edition = published_edition(params[:id])
    posts = edition.posts.visible_to(current_user).includes(:user, comments: :user).order(:created_at).to_a
    @working_on = working_on(posts.map(&:user_id))
    @hidden_user_ids = current_user.blocked_user_ids

    render inertia: "WeeklyEditions/Show", props: {
      edition: { number: edition.number, title: edition.title, publishedAt: edition.published_at },
      posts: posts.map { |post| post_props(post) },
      commentMaxLength: WeeklyComment::MAX_LENGTH,
      canModerate: current_user.admin?,
      newer: WeeklyEdition.published.where("number > ?", edition.number).minimum(:number),
      older: WeeklyEdition.published.where(number: ...edition.number).maximum(:number)
    }
  end

  private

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
      # A hard part nobody else has replied to yet.
      needsReply: post.hard.present? && post.comments.none? { |comment| comment.user_id != post.user_id },
      own: post.user_id == current_user.id,
      comments: post.comments.sort_by(&:created_at).reject { |comment| @hidden_user_ids.include?(comment.user_id) }.map do |comment|
        { id: comment.id, firstName: comment.user.public_name, body: comment.body, createdAt: comment.created_at, own: comment.user_id == current_user.id, byPoster: comment.user_id == post.user_id }
      end
    }
  end
end
