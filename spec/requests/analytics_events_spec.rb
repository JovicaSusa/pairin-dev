require "rails_helper"

# The signup funnel events: queued once something really happened, then sent
# from the next page, either by the PostHog snippet or as an Inertia prop.
RSpec.describe "Analytics funnel events", type: :request do
  def captured_events
    response.body.scan(/posthog\.capture\("([a-z_]+)"/).flatten
  end

  def inertia_events
    page = Nokogiri::HTML(response.body).at("[data-page]")
    page ? JSON.parse(page["data-page"])["props"]["analyticsEvents"].map { |e| e["name"] } : []
  end

  def sent_events = captured_events + inertia_events

  def sign_up(date_of_birth: "1995-03-04", bot_trap: nil)
    post user_registration_path, params: {
      user: { email: "new@example.com", password: "secret-password-123", password_confirmation: "secret-password-123", date_of_birth: },
      bot_trap:
    }.compact
  end

  it "loads PostHog on the signup page, so the funnel can see it" do
    get new_user_registration_path

    expect(response.body).to include("posthog.init")
  end

  describe "signed_up" do
    it "is sent once, on the page after an account is created" do
      sign_up
      follow_redirect!

      expect(sent_events).to eq(["signed_up"])

      get root_path
      expect(sent_events).to be_empty
    end

    it "isn't sent for a bot or a form that fails" do
      sign_up(bot_trap: "spam")
      follow_redirect!
      expect(sent_events).to be_empty

      sign_up(date_of_birth: "")
      expect(sent_events).to be_empty
    end

    it "carries the ref the signup page was opened with, and identifies the new user" do
      get new_user_registration_path(ref: "blog-how-to-find-a-coding-buddy")
      sign_up
      follow_redirect!

      expect(response.body).to include(%(posthog.identify("#{User.last.id}")))
      expect(response.body).to include(%(posthog.capture("signed_up", {"ref":"blog-how-to-find-a-coding-buddy"})))
    end

    it "ignores a ref that isn't a simple value" do
      get new_user_registration_path(ref: "<script>alert(1)</script>")
      sign_up
      follow_redirect!

      expect(response.body).to include(%(posthog.capture("signed_up", {})))
    end

    it "isn't sent for a 16- or 17-year-old" do
      sign_up(date_of_birth: 17.years.ago.to_date.iso8601)
      follow_redirect!

      expect(sent_events).to be_empty
    end
  end

  describe "email_confirmed" do
    it "is sent after a valid confirmation link" do
      user = create(:user, confirmed_at: nil)

      get user_confirmation_path(confirmation_token: user.confirmation_token)
      follow_redirect!

      expect(sent_events).to eq(["email_confirmed"])
      expect(response.body).to include(%(posthog.identify("#{user.id}")))
    end

    it "isn't sent for a bad link" do
      get user_confirmation_path(confirmation_token: "nope")

      expect(sent_events).to be_empty
    end
  end

  describe "search_posted" do
    let(:user) { create(:user) }

    before { sign_in(user) }

    it "is sent after finishing onboarding, with its kind" do
      post onboarding_path, params: { topics: ["Python"] }, as: :json
      follow_redirect!

      expect(sent_events).to eq(["search_posted"])
      page = JSON.parse(Nokogiri::HTML(response.body).at("[data-page]")["data-page"])
      captured = response.body[/posthog\.capture\("search_posted", (\{.*?\})\)/, 1]
      properties = captured ? JSON.parse(captured) : page["props"]["analyticsEvents"].sole["properties"]
      expect(properties).to eq("source" => "onboarding", "kind" => "learning")
    end

    it "is sent after posting a search, with its kind" do
      post users_pair_requests_path, params: { subject: "Learn Rust", description: "Ownership", commitment: "open_ended", kind: "mock_interviews" }
      follow_redirect!

      page = JSON.parse(Nokogiri::HTML(response.body).at("[data-page]")["data-page"])
      events = page["props"]["analyticsEvents"] + response.body.scan(/posthog\.capture\("search_posted", (\{.*?\})\)/).flatten.map { |props| { "properties" => JSON.parse(props) } }
      expect(events.sole["properties"]).to eq("source" => "new_search", "kind" => "mock_interviews")
    end
  end

  it "identifies a signed-in adult by user ID only" do
    user = create(:user)
    sign_in(user)

    get pair_requests_path

    script = Nokogiri::HTML(response.body).css("script").map(&:text).find { |text| text.include?("posthog.init") }
    expect(script).to include(%(posthog.identify("#{user.id}")))
    expect(script).not_to include(user.email)
  end
end
