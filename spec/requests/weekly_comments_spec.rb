require "rails_helper"

RSpec.describe "Replies in Learned & hard parts", type: :request do
  let(:reader) { create(:user, name: "Sam Lee") }
  let(:maya) { create(:user, name: "Maya Jones") }
  let(:edition) { WeeklyEdition.start_next! }
  let!(:post_record) { edition.posts.create!(user: maya, learned: "JOINs", hard: "LeetCode mediums") }

  def props = JSON.parse(Nokogiri::HTML(response.body).at("#app")["data-page"])["props"]
  def shown_post = props["posts"].find { |p| p["id"] == post_record.id }

  before { edition.update!(published_at: Time.current) }

  describe "replying" do
    before { sign_in reader }

    it "adds a reply under the post, and the post no longer needs one" do
      post weekly_edition_post_comments_path(edition, post_record), params: { body: "  Set a 30 minute timer, then read the solution. " }

      expect(response).to redirect_to(weekly_edition_path(edition, anchor: "post-#{post_record.id}"))
      expect(post_record.comments.sole).to have_attributes(user: reader, body: "Set a 30 minute timer, then read the solution.")

      get weekly_edition_path(edition)
      expect(shown_post["needsReply"]).to be(false)
      expect(shown_post["comments"].sole).to include("firstName" => "Sam", "body" => "Set a 30 minute timer, then read the solution.", "own" => true, "byPoster" => false)
    end

    it "explains an empty or too long reply" do
      post weekly_edition_post_comments_path(edition, post_record), params: { body: "   " }
      follow_redirect!
      expect(props.dig("errors", "comment_#{post_record.id}")).to eq("Body can't be blank")

      post weekly_edition_post_comments_path(edition, post_record), params: { body: "a" * 1_001 }
      follow_redirect!
      expect(props.dig("errors", "comment_#{post_record.id}")).to eq("Body is too long (maximum is 1000 characters)")
      expect(post_record.comments).to be_empty
    end

    it "deletes your own reply, and nobody else's" do
      mine = post_record.comments.create!(user: reader, body: "Mine")
      theirs = post_record.comments.create!(user: create(:user), body: "Theirs")

      delete weekly_edition_post_comment_path(edition, post_record, mine)
      expect(WeeklyComment.exists?(mine.id)).to be(false)

      delete weekly_edition_post_comment_path(edition, post_record, theirs)
      expect(response).to have_http_status(:not_found)
      expect(WeeklyComment.exists?(theirs.id)).to be(true)
    end

    it "hides replies from people the reader blocked, or who blocked them" do
      blocked = create(:user, name: "Blocked Person")
      post_record.comments.create!(user: blocked, body: "Hidden")
      post_record.comments.create!(user: create(:user, name: "Tom Smith"), body: "Shown")
      reader.block!(blocked)

      get weekly_edition_path(edition)

      expect(shown_post["comments"].map { |c| c["body"] }).to eq(["Shown"])
    end

    it "can't reply to a post by someone blocked" do
      reader.block!(maya)

      post weekly_edition_post_comments_path(edition, post_record), params: { body: "Hi" }

      expect(response).to have_http_status(:not_found)
      expect(post_record.comments).to be_empty
    end

    it "can't reply in an unpublished edition" do
      draft = WeeklyEdition.start_next!
      draft_post = draft.posts.create!(user: maya, learned: "x")

      post weekly_edition_post_comments_path(draft, draft_post), params: { body: "Hi" }

      expect(response).to have_http_status(:not_found)
    end
  end

  it "still needs a reply when only the poster has commented" do
    post_record.comments.create!(user: maya, body: "Any tips?")
    sign_in reader

    get weekly_edition_path(edition)

    expect(shown_post["needsReply"]).to be(true)
    expect(shown_post["comments"].sole["byPoster"]).to be(true)
  end

  it "doesn't let under-18s reply" do
    sign_in create(:user, date_of_birth: 16.years.ago.to_date)

    post weekly_edition_post_comments_path(edition, post_record), params: { body: "Hi" }

    expect(response).to have_http_status(:not_found)
  end

  describe "deleting a post" do
    it "lets the poster delete their post, with its replies" do
      post_record.comments.create!(user: reader, body: "A reply")
      sign_in maya

      delete weekly_edition_post_path(edition, post_record)

      expect(WeeklyPost.exists?(post_record.id)).to be(false)
      expect(WeeklyComment.count).to eq(0)
      expect(flash[:notice]).to eq("Your post is deleted.")
    end

    it "lets nobody else delete it" do
      sign_in reader

      delete weekly_edition_post_path(edition, post_record)

      expect(response).to have_http_status(:not_found)
      expect(WeeklyPost.exists?(post_record.id)).to be(true)
    end
  end
end
