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
    expect(response).to redirect_to("/tools/mock-interview?q=#{id}#kit")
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

  it "picks a random question at the chosen level, keeping the level" do
    get "/tools/mock-interview?type=coding&level=hard&q=random"

    query = Rack::Utils.parse_query(URI(response.location).query)
    expect(query["level"]).to eq("hard")
    expect(MockInterviewKit.question(query["q"]).level).to eq("Hard")

    follow_redirect!
    expect(html.at('[role="group"][aria-label="Level"] [aria-current]').text.strip).to eq("Hard")
  end

  it "ignores an unknown level" do
    get "/tools/mock-interview?type=coding&level=impossible&q=random"

    expect(Rack::Utils.parse_query(URI(response.location).query)).not_to have_key("level")
  end

  it "has a level filter only for coding, and lets you browse every question of the type" do
    get "/tools/mock-interview?type=coding"

    expect(html.css('[role="group"][aria-label="Level"] a').map { |a| a.text.strip }).to eq(["Any", "Easy", "Medium", "Hard"])
    browse = html.css('[data-mock-interview-target="browseLink"]').map { |a| a["data-id"] }
    expect(browse).to match_array(MockInterviewKit.type("coding").questions.map(&:id))

    get "/tools/mock-interview?type=system_design"

    expect(html.at('[role="group"][aria-label="Level"]')).to be_nil
    expect(html.css('[data-mock-interview-target="browseLink"]').size).to eq(MockInterviewKit.type("system_design").questions.size)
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
      expect(links).to include("/tools/mock-interview?q=#{question.id}#kit")
    end
  end

  it "is linked from the mock interview start guide (also on the partner page) and the how-to post" do
    get "/mock-interview-partner"
    steps = Nokogiri::HTML(response.body).at("#how-to-run-it")
    expect(steps.css("a").map { |a| a["href"] }).to include("https://pairin.dev/tools/mock-interview")

    get "/blog/how-to-run-a-mock-interview"
    expect(Nokogiri::HTML(response.body).css("article a").map { |a| a["href"] }).to include("/tools/mock-interview")

    get "/code-review-partner"
    expect(Nokogiri::HTML(response.body).css("a").map { |a| a["href"] }).not_to include("https://pairin.dev/tools/mock-interview")
  end
end
