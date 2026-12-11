require "rails_helper"

RSpec.describe Partnership, "guide choices" do
  let(:poster) { create(:user) }
  let(:partner) { create(:user) }
  let(:offer) { create(:offer, pair_request: create(:pair_request, user: poster), offerer: partner) }

  let(:partnership) do
    offer.post_message(poster, "Great to meet you")
    offer.propose_partnership!(by: partner)
    offer.accept_proposal!(by: poster)
  end

  it "keeps both partners' choices when they're saved from stale copies" do
    mine = Partnership.find(partnership.id)
    theirs = Partnership.find(partnership.id)

    mine.choose_guide!(poster, open: false)
    theirs.choose_guide!(partner, open: true)

    expect(partnership.reload.guide_choices).to eq(poster.id.to_s => "hidden", partner.id.to_s => "open")
  end
end
