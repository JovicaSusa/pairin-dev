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
end
