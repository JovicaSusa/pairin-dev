require 'rails_helper'

RSpec.describe "Users::PairRequests", type: :request do
  let(:poster) { create(:user) }
  let(:pair_request) { create(:pair_request, user: poster) }

  before { sign_in(poster) }

  describe "posting a request" do
    let(:params) { { subject: "Learn Rust", description: "Ownership and borrowing", commitment: "open_ended" } }

    it "shows the form without weekly hours" do
      get new_users_pair_request_path

      expect(response).to have_http_status(:ok)
    end

    it "posts the request switched on, without weekly hours or time slots" do
      expect { post users_pair_requests_path, params: }.to change(poster.pair_requests, :count).by(1)

      expect(poster.pair_requests.last).not_to be_paused
      expect(Period.where(periodable: poster.pair_requests.last)).to be_empty
    end

    it "saves the kind of partner, defaulting to learning partner" do
      post users_pair_requests_path, params: params.merge(kind: "mock_interviews")
      expect(poster.pair_requests.last.kind).to eq("mock_interviews")

      post users_pair_requests_path, params: params
      expect(poster.pair_requests.last.kind).to eq("learning")
    end

    it "refuses a kind that isn't listed" do
      expect { post users_pair_requests_path, params: params.merge(kind: "mentoring") }.not_to change(PairRequest, :count)

      expect(session[:inertia_errors]).to include(:kind)
    end

    it "refuses a search with no subject" do
      expect { post users_pair_requests_path, params: params.merge(subject: "") }.not_to change(PairRequest, :count)

      expect(session[:inertia_errors]).to include(:subject)
    end
  end

  describe "editing a request" do
    let(:pair_request) { create(:pair_request, user: poster, subject: "Learn Rust", description: "Ownership", commitment: "few_weeks") }
    let!(:rust_tagging) { create(:tagging, taggable: pair_request, tag: create(:tag, name: "rust")) }

    def props
      JSON.parse(Nokogiri::HTML(response.body).at("[data-page]")["data-page"])["props"]
    end

    it "shows the form filled in with what's there now" do
      get edit_users_pair_request_path(pair_request)

      expect(response).to have_http_status(:ok)
      expect(props["pairRequest"]).to include("subject" => "Learn Rust", "description" => "Ownership", "commitment" => "few_weeks", "kind" => "learning")
      expect(props["kinds"].map { |kind| kind["value"] }).to eq(PairRequest::KINDS.keys)
      expect(props["pairRequest"]["taggings"]).to eq([{ "id" => rust_tagging.id, "name" => "rust" }])
    end

    it "saves the changes and keeps the share link" do
      token = pair_request.share_token

      patch users_pair_request_path(pair_request), params: { subject: "Learn Go", description: "Goroutines", commitment: "open_ended", kind: "project" }

      expect(response).to redirect_to(users_pair_requests_path)
      expect(pair_request.reload).to have_attributes(subject: "Learn Go", description: "Goroutines", commitment: "open_ended", kind: "project", share_token: token)
    end

    it "removes and adds tags" do
      patch users_pair_request_path(pair_request), params: {
        taggings_attributes: [
          { id: rust_tagging.id, _destroy: "1", tag_attributes: { name: "rust" } },
          { tag_attributes: { name: "Go" } }
        ]
      }

      expect(pair_request.reload.tags.map(&:name)).to eq(["go"])
    end

    it "leaves offers already sent alone" do
      offer = create(:offer, pair_request:)

      patch users_pair_request_path(pair_request), params: { subject: "Learn Go" }

      expect(pair_request.reload.offers).to eq([offer])
    end

    it "refuses a blank subject and keeps the old one" do
      patch users_pair_request_path(pair_request), params: { subject: "" }

      expect(session[:inertia_errors]).to include(:subject)
      expect(pair_request.reload.subject).to eq("Learn Rust")
    end

    it "doesn't show someone else the form" do
      sign_in(create(:user))

      get edit_users_pair_request_path(pair_request)

      expect(response).to have_http_status(:not_found)
    end

    it "doesn't let someone else save changes" do
      sign_in(create(:user))

      patch users_pair_request_path(pair_request), params: { subject: "Hacked" }


      expect(response).to have_http_status(:not_found)
      expect(pair_request.reload.subject).to eq("Learn Rust")
    end

    it "doesn't touch another search's tags" do
      other_tagging = create(:tagging, taggable: create(:pair_request), tag: create(:tag, name: "elixir"))

      patch users_pair_request_path(pair_request), params: { taggings_attributes: [{ id: other_tagging.id, _destroy: "1" }] }

      expect(response).to have_http_status(:not_found)
      expect(Tagging.exists?(other_tagging.id)).to be(true)
    end
  end

  describe "PATCH /users/pair_requests/:id/pause" do
    it "switches the request off" do
      patch pause_users_pair_request_path(pair_request)

      expect(response).to redirect_to(users_pair_requests_path)
      expect(pair_request.reload).to be_paused
    end

    it "doesn't let someone else switch it off" do
      sign_in(create(:user))

      patch pause_users_pair_request_path(pair_request)

      expect(pair_request.reload).not_to be_paused
    end
  end

  describe "PATCH /users/pair_requests/:id/resume" do
    before { pair_request.update!(paused_at: 1.hour.ago) }

    it "switches the request back on" do
      patch resume_users_pair_request_path(pair_request)

      expect(response).to redirect_to(users_pair_requests_path)
      expect(pair_request.reload).not_to be_paused
    end
  end

  describe "the public board switch" do
    def props
      JSON.parse(Nokogiri::HTML(response.body).at("[data-page]")["data-page"])["props"]
    end

    let(:params) { { subject: "Learn Rust", description: "Ownership and borrowing", commitment: "open_ended" } }

    it "puts a new search on the board unless it's unticked" do
      post users_pair_requests_path, params: params
      expect(poster.pair_requests.last.on_public_board).to be(true)

      post users_pair_requests_path, params: params.merge(on_public_board: false)
      expect(poster.pair_requests.last.on_public_board).to be(false)
    end

    it "is in the form for adults, ticked for a new search, and not for under-18s" do
      get new_users_pair_request_path
      expect(props).to include("canBePublic" => true, "onPublicBoard" => true)

      get edit_users_pair_request_path(pair_request)
      expect(props["pairRequest"]["on_public_board"]).to be(true)

      poster.update_columns(date_of_birth: 17.years.ago.to_date)
      get new_users_pair_request_path
      expect(props["canBePublic"]).to be(false)
    end

    it "can be saved from the edit form" do
      patch users_pair_request_path(pair_request), params: { on_public_board: false }

      expect(pair_request.reload.on_public_board).to be(false)
    end

    it "is on the search card, for adults only" do
      pair_request.update!(on_public_board: false)

      get users_pair_requests_path
      expect(props["pairRequests"].first["on_public_board"]).to be(false)

      poster.update_columns(date_of_birth: 17.years.ago.to_date)
      get users_pair_requests_path
      expect(props["pairRequests"].first["on_public_board"]).to be_nil
    end

    it "turns on and off from the card" do
      pair_request.update!(on_public_board: false)

      patch public_board_users_pair_request_path(pair_request), params: { on: "1" }
      expect(response).to redirect_to(users_pair_requests_path)
      expect(pair_request.reload.on_public_board).to be(true)

      patch public_board_users_pair_request_path(pair_request), params: { on: "0" }
      expect(pair_request.reload.on_public_board).to be(false)
    end

    it "keeps an under-18's searches off the board, so they don't appear when they turn 18" do
      poster.update_columns(date_of_birth: 17.years.ago.to_date)

      post users_pair_requests_path, params: params.merge(on_public_board: true)
      search = poster.pair_requests.last
      expect(search.on_public_board).to be(false)

      patch public_board_users_pair_request_path(search), params: { on: "1" }
      expect(search.reload.on_public_board).to be(false)

      poster.update_columns(date_of_birth: 18.years.ago.to_date - 1)
      get public_board_path
      expect(response.body).not_to include("Learn Rust")
    end

    it "says a switched-off search will show once it's back on" do
      pair_request.update!(on_public_board: false)
      pair_request.switch_off!

      patch public_board_users_pair_request_path(pair_request), params: { on: "1" }

      expect(flash[:notice]).to eq("It'll be on the public board, with your first name, once you switch it back on.")
    end

    it "doesn't let someone else change it" do
      sign_in(create(:user))

      patch public_board_users_pair_request_path(pair_request), params: { on: "0" }

      expect(pair_request.reload.on_public_board).to be(true)
    end
  end
end
