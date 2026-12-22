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
    questions = ["Can I find a mock interview partner on Pairin?", "Can I find someone to review my code?", "Can I swap skills with another developer?", "Can I find an accountability partner for coding?"]
    faq = html.css('script[type="application/ld+json"]').map { |s| JSON.parse(s.text) }.find { |data| data["@type"] == "FAQPage" }

    expect(faq["mainEntity"].map { |q| q["name"] }).to include(*questions)
    expect(html.at("#faq").text).to include(*questions)
  end

  it "has a meta description that mentions the kinds, under 160 characters" do
    description = html.at('meta[name="description"]')["content"]

    expect(description).to include("mock interview partner", "code review swap", "accountability partner")
    expect(description.length).to be <= 160
  end

  it "shows the range of kinds in the hero, with a link to each kind page" do
    hero = html.at("h1").ancestors("section").first
    links = hero.css('nav[aria-label="Ways to pair"] a')

    expect(hero.text).to include("practise mock interviews, swap code reviews or build a project")
    expect(links.map { |a| a["href"] }).to eq(KindPage.all.map(&:path))
    expect(links.map(&:text)).to eq(["Mock interviews", "Code review", "Accountability", "Skill swap", "Projects"])
  end

  it "mentions the kind of partner in how it works, the filters and the Workspace" do
    expect(html.at("#how-it-works").text).to include("Say what kind of partner you want")
    expect(response.body).to include("Filter searches by kind of partner", "filter by kind of partner", "A guide to get started")
  end

  it "has a page title of 60 characters or fewer that names the kinds" do
    title = html.at("title").text

    expect(title).to eq("Pairin: Find a coding, mock interview or code review partner")
    expect(title.length).to be <= 60
  end
end
