require "rails_helper"

RSpec.describe "Admin: Learned & hard parts editions", type: :request do
  let(:admin) { create(:user, admin: true) }
  let(:maya) { create(:user, name: "Maya Jones", email: "maya@example.com") }

  def props = JSON.parse(Nokogiri::HTML(response.body).at("#app")["data-page"])["props"]

  describe "access" do
    it "doesn't exist for anyone but admins" do
      sign_in create(:user)

      get admin_weekly_editions_path

      expect(response).to have_http_status(:not_found)
    end

    it "lets nobody else start an edition" do
      sign_in create(:user)

      post admin_weekly_editions_path

      expect(response).to have_http_status(:not_found)
      expect(WeeklyEdition.count).to eq(0)
    end

    it "asks signed-out visitors to sign in" do
      get admin_weekly_editions_path

      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "editions" do
    before { sign_in admin }

    it "starts the next week's edition, unpublished" do
      post admin_weekly_editions_path
      post admin_weekly_editions_path

      expect(WeeklyEdition.order(:number).pluck(:number)).to eq([1, 2])
      expect(WeeklyEdition.published).to be_empty
      expect(response).to redirect_to(admin_weekly_edition_path(WeeklyEdition.find_by(number: 2)))

      get admin_weekly_editions_path
      expect(props["editions"].map { |e| e["title"] }).to eq(["Week 2 · Learned & hard parts", "Week 1 · Learned & hard parts"])
    end
  end

  describe "posts" do
    let(:edition) { WeeklyEdition.start_next! }

    before { sign_in admin }

    it "adds a reply found by email, in any case, with either part" do
      maya
      post admin_weekly_edition_posts_path(edition), params: { who: "  MAYA@example.com ", learned: "  JOINs in SQL ", hard: "" }

      post_record = edition.posts.sole
      expect(post_record.user).to eq(maya)
      expect(post_record.learned).to eq("JOINs in SQL")
      expect(post_record.hard).to be_nil

      get admin_weekly_edition_path(edition)
      expect(props["posts"].sole).to include("learned" => "JOINs in SQL", "user" => include("email" => "maya@example.com"))
    end

    it "finds someone by their exact name, but never guesses between two" do
      maya
      post admin_weekly_edition_posts_path(edition), params: { who: "maya jones", hard: "Recursion" }
      expect(edition.posts.sole.user).to eq(maya)

      create(:user, name: "Sam Lee")
      create(:user, name: "Sam Lee")
      post admin_weekly_edition_posts_path(edition), params: { who: "Sam Lee", hard: "Recursion" }

      expect(edition.posts.count).to eq(1)
      follow_redirect!
      expect(props.dig("errors", "who")).to eq("More than one account has that name: use the email")
    end

    it "explains what's wrong with a reply" do
      maya
      post admin_weekly_edition_posts_path(edition), params: { who: "nobody@example.com", learned: "x" }
      follow_redirect!
      expect(props.dig("errors", "who")).to eq("No account with that email or name")

      post admin_weekly_edition_posts_path(edition), params: { who: maya.email, learned: " ", hard: "" }
      follow_redirect!
      expect(props.dig("errors", "learned")).to eq("Add what they learned, what was hard, or both")

      post admin_weekly_edition_posts_path(edition), params: { who: maya.email, learned: "a" * 501 }
      follow_redirect!
      expect(props.dig("errors", "learned")).to eq("Learned is too long (maximum is 500 characters)")

      post admin_weekly_edition_posts_path(edition), params: { who: maya.email, learned: "First" }
      post admin_weekly_edition_posts_path(edition), params: { who: maya.email, learned: "Second" }
      follow_redirect!
      expect(props.dig("errors", "who")).to eq("They already have a post this week")
      expect(edition.posts.sole.learned).to eq("First")
    end

    it "edits and deletes a post" do
      record = edition.posts.create!(user: maya, learned: "JOINs")

      patch admin_weekly_edition_post_path(edition, record), params: { learned: "JOINs in SQL", hard: "LeetCode mediums" }
      expect(record.reload).to have_attributes(learned: "JOINs in SQL", hard: "LeetCode mediums")

      delete admin_weekly_edition_post_path(edition, record)
      expect(edition.posts.reload).to be_empty
    end
  end
end
