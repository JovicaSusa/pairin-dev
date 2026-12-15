require "rails_helper"

RSpec.describe OfferMailer, "#proposal_accepted_email" do
  let(:poster) { create(:user) }
  let(:applicant) { create(:user) }
  let(:search) { create(:pair_request, user: poster, kind: "code_review") }
  let(:offer) { create(:offer, pair_request: search, offerer: applicant) }

  before do
    offer.post_message(poster, "Hi")
    offer.propose_partnership!(by: applicant)
    offer.accept_proposal!(by: poster)
  end

  it "points to the How to start guide for the search's kind" do
    body = described_class.with(offer:, recipient: applicant).proposal_accepted_email.body.encoded

    expect(body).to include("guide</a> for code review swaps")
    expect(body).to include("/partners/#{offer.partnership.id}\" style=\"color")
  end
end
