# Entering "Learned & hard parts" editions from people's emailed replies.
class Admin::WeeklyEditionsController < Admin::BaseController
  def index
    render inertia: "Admin/WeeklyEditions", props: {
      editions: WeeklyEdition.order(number: :desc).map { |edition| edition_props(edition, post_counts[edition.id]) }
    }
  end

  def show
    edition = WeeklyEdition.find(params[:id])

    render inertia: "Admin/WeeklyEdition", props: {
      edition: edition_props(edition, edition.posts.count),
      posts: edition.posts.includes(:user).order(:created_at).map { |post| post_props(post) },
      maxLength: WeeklyPost::MAX_LENGTH
    }
  end

  def create
    edition = WeeklyEdition.start_next!

    redirect_to admin_weekly_edition_path(edition), notice: "Started #{edition.title}."
  end

  private

  def post_counts
    @post_counts ||= WeeklyPost.group(:weekly_edition_id).count
  end

  def edition_props(edition, posts_count)
    {
      id: edition.id,
      number: edition.number,
      title: edition.title,
      publishedAt: edition.published_at,
      postsCount: posts_count || 0
    }
  end

  def post_props(post)
    {
      id: post.id,
      learned: post.learned,
      hard: post.hard,
      user: { id: post.user.id, name: post.user.name, email: post.user.email }
    }
  end
end
