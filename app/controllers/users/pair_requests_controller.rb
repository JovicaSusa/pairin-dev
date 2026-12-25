class Users::PairRequestsController < ApplicationController
  include Authenticated
  include Alba::Inertia::Controller
  include SearchCards

  before_action :set_and_authorize_own_pair_request, only: [:edit, :update, :pause, :resume, :public_board]

  def index
    @pair_requests = current_user.pair_requests
      .includes(:tags, :partnership, accepted_offer: :offerer)
      .order(created_at: :desc)

    render inertia: 'Users/PairRequests/Index', props: {
      pairRequests: PairRequestResource.new(@pair_requests),
      matches: PairRequests::Matches.call(@pair_requests.first).map { |match| search_card(match) }
    }
  end

  def new
    @pair_request = current_user.pair_requests.build
    
    # A kind page's button preselects its kind (#281).
    kind = PairRequest::KINDS.key?(params[:kind]) ? params[:kind] : "learning"
    render inertia: 'Users/PairRequests/New', props: form_props.merge(kind:, onPublicBoard: current_user.adult?)
  end

  def edit
    render inertia: 'Users/PairRequests/Edit', props: form_props.merge(
      pairRequest: {
        id: @pair_request.id,
        subject: @pair_request.subject,
        description: @pair_request.description,
        kind: @pair_request.kind,
        commitment: @pair_request.commitment,
        on_public_board: @pair_request.on_public_board,
        taggings: @pair_request.taggings.includes(:tag).map { |tagging| { id: tagging.id, name: tagging.tag.name } }
      }
    )
  end

  # Offers already sent stay as they are, and the share link doesn't change.
  def update
    if @pair_request.update(pair_request_params)
      redirect_to users_pair_requests_path, notice: "Partner search updated."
    else
      redirect_back_or_to edit_users_pair_request_path(@pair_request), inertia: { errors: @pair_request.errors.to_hash(true) }
    end
  end

  def create
    @pair_request = current_user.pair_requests.build(pair_request_params)

    if @pair_request.save
      track_event("search_posted", { source: "new_search", kind: @pair_request.kind })
      redirect_to users_pair_requests_path, notice: "Partner search posted! Good luck"
    else
      redirect_back_or_to new_users_pair_request_path, inertia: { errors: @pair_request.errors.to_hash(true) }
    end
  end

  def pause
    @pair_request.switch_off!
    redirect_to users_pair_requests_path, notice: "Partner search switched off. It's hidden from others until you switch it back on."
  end

  def resume
    if @pair_request.switch_on!
      redirect_to users_pair_requests_path, notice: "Partner search switched on. Others can see it and apply again."
    else
      redirect_to users_pair_requests_path, alert: "This partner search has found its partner, so it stays off."
    end
  end

  # The "Show on the public board" switch on the user's own search card.
  # update_columns skips the model's adult-only rule, so it's checked here too.
  def public_board
    on = params[:on] == "1" && current_user.adult?
    @pair_request.update_columns(on_public_board: on, updated_at: Time.current)
    redirect_to users_pair_requests_path, notice: public_board_notice(on)
  end

  private

  def public_board_notice(on)
    return "Taken off the public board. Your share link still works." unless on
    return "It'll be on the public board, with your first name, once you switch it back on." if @pair_request.paused?

    "Shown on the public board, with your first name."
  end

  def set_and_authorize_own_pair_request
    @pair_request = current_user.pair_requests.find(params[:id])

    authorize @pair_request, policy_class: Users::PairRequestPolicy
  end

  def form_props
    {
      tags: TagResource.new(Tag.select(:id, :name)),
      kinds: PairRequest.kind_options,
      commitments: PairRequest::COMMITMENTS.map { |value, label| { value:, label: } },
      # Under-18s are never on the board, so they get no switch.
      canBePublic: current_user.adult?
    }
  end

  def pair_request_params
    params
      .permit(
        :subject,
        :description,
        :kind,
        :commitment,
        :on_public_board,
        # An id from another search's tagging raises RecordNotFound, so it can't be touched.
        taggings_attributes: [:id, :_destroy, tag_attributes: [:name]]
      )
  end
end
