require "rails_helper"

RSpec.describe "Mock interview kit", type: :request do
  def html = Nokogiri::HTML(response.body)

  it "shows the coding kit with no question picked, canonical without any query" do
    get "/tools/mock-interview?type=coding&utm_source=x"

    expect(response).to have_http_status(:ok)
    expect(html.at("h1").text).to eq("Mock interview kit")
    expect(html.at('link[rel="canonical"]')["href"]).to eq("https://pairin.dev/tools/mock-interview")
    expect(html.at('nav[aria-label="Interview type"] [aria-current]').text.strip).to eq("Coding")
    expect(response.body).to include("Pick a coding question")
    expect(html.css("fieldset[data-criterion]").map { |f| f["data-criterion"] })
      .to eq(["Communication", "Problem solving", "Code", "Testing"])
  end

  it "switches type, with that type's phases and scorecard" do
    get "/tools/mock-interview?type=behavioural"

    expect(html.at('nav[aria-label="Interview type"] [aria-current]').text.strip).to eq("Behavioural")
    expect(html.css("fieldset[data-criterion]").first["data-criterion"]).to eq("Situation and task")
    phases = JSON.parse(html.at("main")["data-mock-interview-phases-value"])
    expect(phases.sum(&:last)).to eq(30)
  end

  it "falls back to coding for an unknown type" do
    get "/tools/mock-interview?type=nope"

    expect(html.at('nav[aria-label="Interview type"] [aria-current]').text.strip).to eq("Coding")
  end

  it "shows a question from its link, with its hint and a link to send to the partner" do
    question = MockInterviewKit.question("design-rate-limiter")

    get "/tools/mock-interview?q=#{question.id}"

    expect(html.at('nav[aria-label="Interview type"] [aria-current]').text.strip).to eq("System design")
    expect(html.at("main")["data-mock-interview-question-value"]).to eq(question.text)
    expect(html.at("details").text).to include(question.hint)
    expect(html.at('input[data-mock-interview-target="link"]')["value"])
      .to eq("https://pairin.dev/tools/mock-interview?q=design-rate-limiter")
  end

  it "ignores an unknown question" do
    get "/tools/mock-interview?q=nope"

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Pick a coding question")
  end

  it "picks a random question of the chosen type and redirects to its link" do
    get "/tools/mock-interview?type=behavioural&q=random"

    id = Rack::Utils.parse_query(URI(response.location).query)["q"]
    expect(response).to redirect_to("/tools/mock-interview?q=#{id}")
    expect(MockInterviewKit.question(id).type).to eq("behavioural")
  end

  it "never picks the question you asked to skip" do
    first = MockInterviewKit.type("coding").questions.first.id

    picks = Array.new(30) do
      get "/tools/mock-interview?type=coding&q=random&not=#{first}"
      Rack::Utils.parse_query(URI(response.location).query)["q"]
    end

    expect(picks).not_to include(first)
  end

  it "asks visitors to sign up with the tool's ref" do
    get "/tools/mock-interview"

    expect(html.css("a").map { |a| a["href"] }).to include("/users/sign_up?ref=tool-mock-interview", "/mock-interview-partner", "/blog/how-to-run-a-mock-interview")
  end

  it "sends signed-in people straight to a new mock interview search" do
    sign_in create(:user)

    get "/tools/mock-interview"

    expect(html.css("a").map { |a| a["href"] }).to include("/users/pair_requests/new?kind=mock_interviews&ref=tool-mock-interview")
  end

  it "links every question in the kit" do
    get "/tools/mock-interview"

    links = html.css("a").map { |a| a["href"] }
    MockInterviewKit.types.flat_map(&:questions).each do |question|
      expect(links).to include("/tools/mock-interview?q=#{question.id}")
    end
  end

  it "is linked from the mock interview partner page and the how-to post" do
    get "/mock-interview-partner"
    expect(Nokogiri::HTML(response.body).css("a").map { |a| a["href"] }).to include("/tools/mock-interview")

    get "/blog/how-to-run-a-mock-interview"
    expect(Nokogiri::HTML(response.body).css("article a").map { |a| a["href"] }).to include("/tools/mock-interview")

    get "/code-review-partner"
    expect(Nokogiri::HTML(response.body).css("a").map { |a| a["href"] }).not_to include("/tools/mock-interview")
  end
end
