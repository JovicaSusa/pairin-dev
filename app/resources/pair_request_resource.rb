class PairRequestResource < ApplicationResource
  attributes :id, :subject, :description, :commitment_label, :kind_label

  # Only while it can be applied to, and never for under-18s.
  attribute :share_path do |pair_request|
    "/s/#{pair_request.share_token}" if pair_request.taking_applications? && pair_request.shareable?
  end

  # Whether it's listed on the signed-out board; nil for under-18s, who never are.
  attribute :on_public_board do |pair_request|
    pair_request.on_public_board if pair_request.shareable?
  end

  attribute :paused do |pair_request|
    pair_request.paused?
  end

  many :tags, resource: TagResource

  attribute :accepted_offer do |pair_request|
    offer = pair_request.accepted_offer
    if offer
      profile = offer.offerer.profile_for_others

      {
        offerer_name: profile[:name],
        offerer_image: profile[:image_url],
        offerer_profession: profile[:profession],
        offerer_level: profile[:level]
      }
    end
  end
end
