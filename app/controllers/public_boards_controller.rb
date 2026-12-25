# The public board of open partner searches (#290): readable with no account
# and indexable. Cards show the poster's first name only.
class PublicBoardsController < ApplicationController
  layout "marketing"

  PER_PAGE = 20

  def show
    # Signed-in people browse with their age group and blocks applied.
    return redirect_to pair_requests_path(q: { kind_eq: kind, tags_name_eq: tag }.compact) if user_signed_in?

    searches = PairRequest.on_public_board
    searches = searches.public_send("kind_#{kind}") if kind
    searches = searches.where(id: Tagging.where(taggable_type: "PairRequest").joins(:tag).where(tags: { name: tag }).select(:taggable_id)) if tag

    @pagy, @searches = pagy(searches.includes(:user, :tags).order(created_at: :desc, id: :desc), items: PER_PAGE, overflow: :empty_page)
    @kind = kind
    @tag = tag
    @tags = Tag.joins(:taggings).where(taggings: { taggable_type: "PairRequest", taggable_id: PairRequest.on_public_board.select(:id) }).distinct.order(:name).pluck(:name)
  end

  private

  def kind
    params[:kind] if PairRequest::KINDS.key?(params[:kind])
  end

  def tag
    params[:tag].presence
  end
end
