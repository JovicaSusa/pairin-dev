# One person's reply in an edition. "who" is their email, or a name that
# matches exactly one account: never guess between people.
class Admin::WeeklyPostsController < Admin::BaseController
  before_action :set_edition

  def create
    user = find_user(params[:who].to_s)
    return back_with(who: @lookup_error) unless user

    post = @edition.posts.new(user:, **post_params)
    return back_with(post_errors(post)) unless post.save

    redirect_to admin_weekly_edition_path(@edition), notice: "Added #{user.name || user.email}."
  end

  def update
    post = @edition.posts.find(params[:id])
    return back_with(post_errors(post)) unless post.update(post_params)

    redirect_to admin_weekly_edition_path(@edition), notice: "Saved."
  end

  def destroy
    @edition.posts.find(params[:id]).destroy!

    redirect_to admin_weekly_edition_path(@edition), notice: "Deleted."
  end

  private

  def set_edition
    @edition = WeeklyEdition.find_by!(number: params[:weekly_edition_id])
  end

  def post_params
    { learned: params[:learned].to_s, hard: params[:hard].to_s }
  end

  def find_user(who)
    who = who.strip
    return (@lookup_error = "Enter an email or name") && nil if who.blank?

    by_email = User.find_by("LOWER(email) = ?", who.downcase)
    return by_email if by_email

    matches = User.where("LOWER(name) = ?", who.downcase).limit(2).to_a
    @lookup_error = matches.empty? ? "No account with that email or name" : "More than one account has that name: use the email"
    matches.one? ? matches.first : nil
  end

  # Keyed by the form's fields: "who" for the person, "learned" for "add something".
  def post_errors(post)
    post.errors.each_with_object({}) do |error, errors|
      key = { base: :learned, user_id: :who }.fetch(error.attribute, error.attribute)
      errors[key] ||= if error.type == :minor then "They're under 18, so their reply can't go in an edition"
      elsif error.attribute == :user_id then "They already have a post this week"
      else error.full_message
      end
    end
  end

  def back_with(errors)
    redirect_to admin_weekly_edition_path(@edition), inertia: { errors: }
  end
end
