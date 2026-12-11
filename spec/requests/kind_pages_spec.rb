require "rails_helper"

RSpec.describe "Kind pages", type: :request do
  def json_ld
    Nokogiri::HTML(response.body).css('script[type="application/ld+json"]').map { |s| JSON.parse(s.text) }
  end

  KindPage.all.each do |page|
    it "shows #{page.path} with its own heading, title, how-to and FAQ" do
      get page.path

      expect(response).to have_http_status(:ok)
      html = Nokogiri::HTML(response.body)
      expect(html.at("h1").text).to eq(page.h1)
      expect(html.at("title").text).to eq("#{page.title} - Pairin")
      expect(html.at('meta[name="description"]')["content"]).to eq(page.description)
      expect(html.at('link[rel="canonical"]')["href"]).to eq("https://pairin.dev#{page.path}")
      steps = html.at("#how-to-run-it").text.squish
      page.steps.each { |step| expect(steps).to include(step[:text]) }

      faq = json_ld.find { |data| data["@type"] == "FAQPage" }
      expect(faq["mainEntity"].map { |q| q["name"] }).to eq(page.faqs.map { |f| f[:q] })
    end

    it "links #{page.path} to the other five kinds and back home" do
      get page.path

      links = Nokogiri::HTML(response.body).css("a").map { |a| a["href"] }
      expect(links).to include(*page.others.map(&:path), "/")
      expect(links).not_to include(page.path)
    end

    it "lists Learning partner, linking home, with the other kinds on #{page.path}" do
      get page.path

      section = Nokogiri::HTML(response.body).css("section").find { |s| s.text.include?("Other ways to pair") }
      expect(section.css("li a").map { |a| a["href"] }).to eq(["/"] + page.others.map(&:path))
      expect(section.text).to include(PairRequest::KINDS["learning"][:label])
    end
  end

  it "shows a made-up example, a share image, icons, a footer and a Login link" do
    get "/mock-interview-partner"

    html = Nokogiri::HTML(response.body)
    expect(html.at('[role="img"]')["aria-label"]).to include("made up")
    expect(html.at('[role="img"]').text).to include("Example", "React interview prep")
    expect(html.at('meta[property="og:image"]')["content"]).to include("og-mock_interviews")
    expect(html.css("svg").size).to be >= 6
    expect(html.at("footer").text).to include("Privacy policy", "Blog")
    expect(html.css("a").map { |a| a["href"] }).to include("/users/sign_in", "/#how-it-works")
  end

  it "has a share image for every kind page" do
    KindPage.all.each { |page| expect(Rails.root.join("app/assets/images/og-#{page.kind}.png")).to exist }
  end

  it "says it's new instead of showing a small count" do
    get "/code-review-partner"

    expect(response.body).to include("New on Pairin: be one of the first to post a code review swap search.")
  end

  describe "the button" do
    it "sends someone signed out to sign up, with a ref" do
      get "/mock-interview-partner"

      expect(response.body).to include('href="/users/sign_up?ref=mock-interview-partner-page"')
    end

    it "opens the search form with the kind preselected when signed in" do
      sign_in(create(:user))
      get "/mock-interview-partner"
      expect(response.body).to include("/users/pair_requests/new?kind=mock_interviews&amp;ref=mock-interview-partner-page")

      get new_users_pair_request_path(kind: "mock_interviews")
      expect(JSON.parse(Nokogiri::HTML(response.body).at("[data-page]")["data-page"]).dig("props", "kind")).to eq("mock_interviews")

      get new_users_pair_request_path(kind: "mentoring")
      expect(JSON.parse(Nokogiri::HTML(response.body).at("[data-page]")["data-page"]).dig("props", "kind")).to eq("learning")
    end
  end

  describe "the open-search count" do
    let(:adult) { create(:user) }

    it "only shows from #{KindPage::SHOW_COUNT_FROM}, counting open adult searches of that kind" do
      create_list(:pair_request, KindPage::SHOW_COUNT_FROM - 1, kind: "code_review", user: adult)
      create(:pair_request, kind: "code_review", user: create(:user, date_of_birth: 17.years.ago.to_date))
      create(:pair_request, kind: "code_review", user: adult, paused_at: 1.hour.ago)
      create(:pair_request, kind: "mock_interviews", user: adult)

      get "/code-review-partner"
      expect(response.body).not_to include("open code review swap searches")

      create(:pair_request, kind: "code_review", user: adult)
      get "/code-review-partner"
      expect(response.body).to include("#{KindPage::SHOW_COUNT_FROM} open code review swap searches right now")
    end
  end

  it "lists every kind page in the sitemap" do
    get sitemap_path

    KindPage.all.each { |page| expect(response.body).to include("https://pairin.dev#{page.path}") }
  end

  it "lists every kind in pricing.md, keeping the fair-use limits" do
    body = Rails.public_path.join("pricing.md").read

    expect(body).to include(*PairRequest::KINDS.values.map { |kind| kind[:label].downcase })
    expect(body).to include("no paid plans", "Fair-use limits")
  end

  it "serves llms.txt with every kind page" do
    body = Rails.public_path.join("llms.txt").read

    KindPage.all.each { |page| expect(body).to include("https://pairin.dev#{page.path}") }
  end
end
