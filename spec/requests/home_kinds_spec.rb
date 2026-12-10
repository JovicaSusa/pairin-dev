require "rails_helper"

RSpec.describe "Home page kinds of partner", type: :request do
  before { get root_path }

  let(:html) { Nokogiri::HTML(response.body) }

  it "lists all six kinds, linking five to their own pages" do
    section = html.at("#kinds")

    expect(section.text).to include(*PairRequest::KINDS.values.map { |kind| kind[:label] })
    expect(section.css("a").map { |a| a["href"] }).to include(*KindPage.all.map(&:path), "/users/sign_up?ref=home-kinds")
  end

  it "answers the new FAQ questions on the page and in the FAQ JSON-LD" do
    questions = ["Can I find a mock interview partner on Pairin?", "Can I find someone to review my code?", "Can I find an accountability partner for coding?"]
    faq = html.css('script[type="application/ld+json"]').map { |s| JSON.parse(s.text) }.find { |data| data["@type"] == "FAQPage" }

    expect(faq["mainEntity"].map { |q| q["name"] }).to include(*questions)
    expect(html.at("#faq").text).to include(*questions)
  end

  it "has a meta description that mentions the kinds, under 160 characters" do
    description = html.at('meta[name="description"]')["content"]

    expect(description).to include("mock interview partner", "code review swap", "accountability partner")
    expect(description.length).to be <= 160
  end
end
