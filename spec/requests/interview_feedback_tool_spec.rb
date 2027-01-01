require "rails_helper"

RSpec.describe "Interview feedback form", type: :request do
  def html = Nokogiri::HTML(response.body)
  def shown_set = html.css("[data-interview-feedback-target=set]").reject { |set| set["class"].to_s.include?("hidden") }.sole

  it "shows the coding questions, canonical without any query" do
    get "/tools/interview-feedback?utm_source=x"

    expect(response).to have_http_status(:ok)
    expect(html.at("h1").text).to eq("Mock interview feedback form")
    expect(html.at('link[rel="canonical"]')["href"]).to eq("https://pairin.dev/tools/interview-feedback")
    expect(html.at('nav[aria-label="Interview type"] [aria-current]').text.strip).to eq("Coding")
    expect(shown_set["data-type"]).to eq("coding")
    expect(shown_set.css("fieldset").size).to eq(InterviewFeedback.type("coding").items.size)
    expect(shown_set.css("input[type=radio]").map { |i| i["value"] }.uniq).to eq(["yes", "no"])
  end

  it "shows another type from the query, and falls back to coding for an unknown one" do
    get "/tools/interview-feedback?type=system_design"
    expect(shown_set["data-type"]).to eq("system_design")

    get "/tools/interview-feedback?type=nope"
    expect(shown_set["data-type"]).to eq("coding")
  end

  it "lists every fix on the page, so it works without JavaScript" do
    get "/tools/interview-feedback"

    InterviewFeedback.types.flat_map(&:items).each do |item|
      expect(response.body).to include(ERB::Util.html_escape(item.tip))
    end
  end

  it "ends every question with a question mark and has unique ids per type" do
    InterviewFeedback.types.each do |type|
      expect(type.items.map(&:id)).to eq(type.items.map(&:id).uniq)
      expect(type.items.map(&:question)).to all(end_with("?"))
    end
  end

  it "links to signing up with a ref, the kit, and back from the kit" do
    get "/tools/interview-feedback"
    expect(response.body).to include("/users/sign_up?ref=tool-interview-feedback", 'href="/tools/mock-interview"')

    get "/tools/mock-interview?type=behavioural"
    expect(response.body).to include("/tools/interview-feedback?type=behavioural")
  end

  it "is in the sitemap" do
    get "/sitemap.xml"

    expect(response.body).to include("https://pairin.dev/tools/interview-feedback")
  end
end
