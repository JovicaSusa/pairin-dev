# The public board of open partner searches (#290): readable with no account
# and indexable. Cards show the poster's first name only.
class PublicBoardsController < ApplicationController
  layout "marketing"

  PER_PAGE = 20

  def show
    # Signed-in people browse with their age group and blocks applied.
    return redirect_to pair_requests_path(q: { kind_eq: kind, tags_name_eq: tag }.compact) if user_signed_in?

    searches = filtered(PairRequest.on_public_board)

    @pagy, @searches = pagy(searches.includes(:user, :tags).order(created_at: :desc, id: :desc), items: PER_PAGE, overflow: :empty_page)
    # Open searches adults see once signed in but whose owners kept off the board,
    # so a short board doesn't read as all there is.
    @members_only_count = filtered(members_only_searches).count
    @kind = kind
    @tag = tag
    @tags = Tag.joins(:taggings).where(taggings: { taggable_type: "PairRequest", taggable_id: PairRequest.on_public_board.select(:id) }).distinct.order(:name).pluck(:name)
  end

  private

  def filtered(searches)
    searches = searches.public_send("kind_#{kind}") if kind
    searches = searches.where(id: Tagging.where(taggable_type: "PairRequest").joins(:tag).where(tags: { name: tag }).select(:taggable_id)) if tag
    searches
  end

  def members_only_searches
    PairRequest.switched_on.where(on_public_board: false).where.missing(:partnership)
      .where(user: User.adults.where(suspended_at: nil))
  end

  def kind
    params[:kind] if PairRequest::KINDS.key?(params[:kind])
  end

  def tag
    params[:tag].presence
  end
end
