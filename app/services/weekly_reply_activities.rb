# Adds an entry to the activity list of everyone told about a new reply in
# "Learned & hard parts" (the poster and earlier repliers), linking to the post.
class WeeklyReplyActivities
  def self.call(comment)
    post = comment.post
    name = comment.user.public_name
    url = Rails.application.routes.url_helpers.weekly_edition_path(post.weekly_edition, anchor: "post-#{post.id}")

    User.where(id: comment.recipient_ids).find_each do |recipient|
      Activity.create!(
        receiver: recipient,
        title: recipient.id == post.user_id ? "#{name} replied to your post" : "#{name} also replied to #{post.user.public_name}'s post",
        content: comment.body.squish.truncate(140),
        url:
      )
    end
  end
end
