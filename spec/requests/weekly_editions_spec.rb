require "rails_helper"

RSpec.describe "Learned & hard parts editions", type: :request do
  let(:reader) { create(:user) }
  let(:maya) { create(:user, name: "Maya Jones") }
  let(:edition) { WeeklyEdition.start_next! }

  def props = JSON.parse(Nokogiri::HTML(response.body).at("#app")["data-page"])["props"]

  def publish(edition)
    edition.posts.create!(user: maya, learned: "JOINs in SQL", hard: "LeetCode mediums") if edition.posts.none?
    edition.publish!
    edition
  end

  describe "reading" do
    before { sign_in reader }

    it "lists published editions, newest first, and never unpublished ones" do
      publish(edition)
      second = publish(WeeklyEdition.start_next!)
      draft = WeeklyEdition.start_next!
      draft.posts.create!(user: maya, learned: "Secret draft")

      get weekly_editions_path

      expect(props["editions"].map { |e| e["number"] }).to eq([second.number, edition.number])

      get weekly_edition_path(draft)
      expect(response).to have_http_status(:not_found)
    end

    it "shows each post with the first name only, learned, hard and whether it needs a reply" do
      publish(edition)
      edition.posts.create!(user: create(:user, name: "Tom Smith"), learned: "Closures")

      get weekly_edition_path(edition)

      expect(response).to have_http_status(:ok)
      expect(props["edition"]["title"]).to eq("Week 1 · Learned & hard parts")
      expect(props["posts"].map { |p| p.slice("firstName", "learned", "hard", "needsReply") }).to eq([
        { "firstName" => "Maya", "learned" => "JOINs in SQL", "hard" => "LeetCode mediums", "needsReply" => true },
        { "firstName" => "Tom", "learned" => "Closures", "hard" => nil, "needsReply" => false }
      ])
      expect(response.body).not_to include(maya.email)
    end

    it "shows what each poster is working on, from their newest switched-on search" do
      publish(edition)
      create(:pair_request, user: maya, subject: "Older search", created_at: 2.days.ago)
      create(:pair_request, user: maya, subject: "Interview prep (DSA)")
      create(:pair_request, user: maya, subject: "Paused one", created_at: 1.minute.from_now).switch_off!
      edition.posts.create!(user: create(:user, name: "Tom Smith"), learned: "Closures")

      get weekly_edition_path(edition)

      expect(props["posts"].map { |p| p.values_at("firstName", "workingOn") }).to eq([["Maya", "Interview prep (DSA)"], ["Tom", nil]])
    end

    it "hides posts from people the reader blocked, or who blocked the reader" do
      publish(edition)
      blocked = create(:user, name: "Blocked Person")
      blocker = create(:user, name: "Blocker Person")
      edition.posts.create!(user: blocked, learned: "Hidden one")
      edition.posts.create!(user: blocker, learned: "Hidden two")
      reader.block!(blocked)
      blocker.block!(reader)

      get weekly_edition_path(edition)

      expect(props["posts"].map { |p| p["firstName"] }).to eq(["Maya"])

      get weekly_editions_path
      expect(props["editions"].sole["postsCount"]).to eq(1)
    end

    it "links to the weeks either side" do
      first = publish(edition)
      second = publish(WeeklyEdition.start_next!)

      get weekly_edition_path(first)
      expect(props.values_at("older", "newer")).to eq([nil, second.number])

      get weekly_edition_path(second)
      expect(props.values_at("older", "newer")).to eq([first.number, nil])
    end

    it "shows the menu link to adults" do
      get weekly_editions_path

      expect(props["nav"]).to include("weekly" => true, "admin" => false)
    end
  end

  describe "under-18s" do
    let(:minor) { create(:user, date_of_birth: 16.years.ago.to_date) }

    before { sign_in minor }

    it "can't open an edition" do
      publish(edition)

      get weekly_edition_path(edition)

      expect(response).to have_http_status(:not_found)
    end

    it "get no menu link" do
      get activities_path

      expect(props["nav"]["weekly"]).to be(false)
    end
  end

  it "asks signed-out visitors to sign in" do
    get weekly_editions_path

    expect(response).to redirect_to(new_user_session_path)
  end

  describe "publishing" do
    before { sign_in create(:user, admin: true) }

    it "publishes an edition with posts, once" do
      edition.posts.create!(user: maya, learned: "JOINs")

      post publish_admin_weekly_edition_path(edition)

      published_at = edition.reload.published_at
      expect(published_at).to be_present

      travel 1.hour do
        post publish_admin_weekly_edition_path(edition)
      end
      expect(edition.reload.published_at).to eq(published_at)
    end

    it "won't publish an empty edition" do
      post publish_admin_weekly_edition_path(edition)

      expect(edition.reload).not_to be_published
      expect(flash[:alert]).to eq("Add at least one post first.")
    end

    it "refuses a reply from an under-18" do
      minor = create(:user, date_of_birth: 16.years.ago.to_date)

      post admin_weekly_edition_posts_path(edition), params: { who: minor.email, learned: "x" }
      follow_redirect!

      expect(props.dig("errors", "who")).to eq("They're under 18, so their reply can't go in an edition")
      expect(edition.posts).to be_empty
    end
  end
end
