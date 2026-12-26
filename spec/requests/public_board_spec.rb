require "rails_helper"

RSpec.describe "Public board of open searches", type: :request do
  let(:poster) { create(:user, name: "Maya Jones", email: "maya@example.com", profession: "Teacher") }
  let!(:search) { create(:pair_request, user: poster, subject: "Python buddy", description: "Work through a course", kind: "mock_interviews") }

  def subjects
    Nokogiri::HTML(response.body).css("main li h3").map { |h| h.text.strip }
  end

  def partner_up(pair_request)
    offer = create(:offer, pair_request:)
    offer.post_message(pair_request.user, "Hi")
    offer.propose_partnership!(by: offer.offerer)
    offer.accept_proposal!(by: pair_request.user)
  end

  describe "who is listed" do
    it "lists an open search by an adult, newest first" do
      create(:pair_request, subject: "Rust pairing", created_at: 1.minute.from_now)

      get public_board_path

      expect(response).to have_http_status(:ok)
      expect(subjects).to eq(["Rust pairing", "Python buddy"])
    end

    it "leaves out searches that are off, partnered, opted out, by under-18s, by people with no date of birth or suspended" do
      create(:pair_request, subject: "Switched off").switch_off!
      partner_up(create(:pair_request, subject: "Partnered"))
      create(:pair_request, subject: "Opted out", on_public_board: false)
      create(:pair_request, subject: "Under 18", user: create(:user, date_of_birth: 17.years.ago.to_date))
      create(:pair_request, subject: "No birthday", user: create(:user).tap { |u| u.update_columns(date_of_birth: nil) })
      create(:pair_request, subject: "Suspended", user: create(:user).tap { |u| u.update_columns(suspended_at: Time.current) })

      get public_board_path

      expect(subjects).to eq(["Python buddy"])
    end

    it "starts searches from before the board off it, and new ones on it" do
      expect(PairRequest.new.on_public_board).to be(true)
      expect(PairRequest.column_defaults["on_public_board"]).to be(true)
    end
  end

  describe "a card" do
    it "shows the subject, kind, commitment, tags and first name, linking to apply" do
      create(:tagging, taggable: search, tag: create(:tag, name: "python"))

      get public_board_path

      card = Nokogiri::HTML(response.body).at("main li")
      expect(card.text.squish).to include("Python buddy", "Mock interview partner", "1–3 months", "python", "Maya", "posted")
      expect(card.at("a:contains('Apply to Maya')")["href"]).to eq(public_search_apply_path(token: search.share_token))
    end

    it "never shows the full name, email, profile or description" do
      get public_board_path

      expect(response.body).not_to include("Jones", "maya@example.com", "Teacher", "Work through a course")
    end

    it "uses the fallback name when the poster has none" do
      poster.update_columns(name: nil)

      get public_board_path

      expect(response.body).to include("A Pairin member", ">Apply<")
      expect(response.body).not_to include("Apply to A")
    end
  end

  describe "filters" do
    let!(:other) { create(:pair_request, subject: "Learn Go", kind: "learning") }

    it "filters by kind" do
      get public_board_path(kind: "mock_interviews")

      expect(subjects).to eq(["Python buddy"])
      expect(Nokogiri::HTML(response.body).at("h1").text).to eq("Open mock interview partner searches")
    end

    it "filters by tag" do
      create(:tagging, taggable: other, tag: create(:tag, name: "go"))

      get public_board_path(tag: "go")

      expect(subjects).to eq(["Learn Go"])
    end

    it "ignores an unknown kind" do
      get public_board_path(kind: "nope")

      expect(subjects).to contain_exactly("Python buddy", "Learn Go")
    end

    it "says so when nothing matches" do
      get public_board_path(kind: "code_review")

      expect(response.body).to include("No public searches like that right now.")
    end
  end

  describe "searches only members see" do
    def note = Nokogiri::HTML(response.body).at("main").text.squish

    it "counts open adult searches kept off the board, so a short board isn't read as all there is" do
      create(:pair_request, subject: "Private one", on_public_board: false)
      create(:pair_request, subject: "Private two", on_public_board: false)
      create(:pair_request, subject: "Off and private", on_public_board: false).switch_off!
      partner_up(create(:pair_request, subject: "Partnered and private", on_public_board: false))
      create(:pair_request, subject: "Minor", user: create(:user, date_of_birth: 17.years.ago.to_date))
      create(:pair_request, subject: "Suspended", on_public_board: false, user: create(:user).tap { |u| u.update_columns(suspended_at: Time.current) })

      get public_board_path

      expect(subjects).to eq(["Python buddy"])
      expect(note).to include("Members can see 2 more open searches.")
      expect(Nokogiri::HTML(response.body).css("main a").map { |a| a["href"] })
        .to include(new_user_registration_path(ref: "board-members-only"))
    end

    it "counts within the chosen kind, in the singular for one" do
      create(:pair_request, kind: "mock_interviews", on_public_board: false)
      create(:pair_request, kind: "learning", on_public_board: false)

      get public_board_path(kind: "mock_interviews")

      expect(note).to include("Members can see 1 more open search like that.")
    end

    it "counts within the chosen topic" do
      python = create(:tag, name: "python")
      create(:tagging, taggable: create(:pair_request, on_public_board: false), tag: python)
      create(:pair_request, on_public_board: false)

      get public_board_path(tag: "python")

      expect(note).to include("Members can see 1 more open search like that.")
    end

    it "reads well for every kind" do
      PairRequest::KINDS.each_key do |kind|
        create(:pair_request, kind:, on_public_board: false)

        get public_board_path(kind:)

        expect(note).to include("Members can see 1 more open search like that.")
      end
    end

    it "shows the count even when nothing public matches" do
      create(:pair_request, kind: "code_review", on_public_board: false)

      get public_board_path(kind: "code_review")

      expect(note).to include("No public searches like that right now.")
      expect(note).to include("Members can see 1 more open search like that.")
    end

    it "says nothing when every open search is public" do
      get public_board_path

      expect(note).not_to include("Members can see")
    end
  end

  describe "search engines" do
    it "can be indexed, keeps the kind in its canonical URL and drops the tag" do
      get public_board_path(kind: "mock_interviews", tag: "python")

      html = Nokogiri::HTML(response.body)
      expect(html.at('link[rel="canonical"]')["href"]).to eq("https://pairin.dev/searches?kind=mock_interviews")
      expect(html.at('meta[name="robots"]')).to be_nil
      expect(response.headers["X-Robots-Tag"].to_s).not_to include("noindex")
    end

    it "is in the sitemap" do
      get sitemap_path

      expect(response.body).to include("<loc>https://pairin.dev/searches</loc>")
    end

    it "keeps share pages out of search engines" do
      get public_search_path(token: search.share_token)

      expect(response.headers["X-Robots-Tag"]).to include("noindex")
    end
  end

  it "pages through more than #{PublicBoardsController::PER_PAGE} searches" do
    create_list(:pair_request, PublicBoardsController::PER_PAGE, user: poster)

    get public_board_path
    expect(subjects.size).to eq(PublicBoardsController::PER_PAGE)
    expect(response.body).to include("Older →")

    get public_board_path(page: 2)
    expect(subjects).to eq(["Python buddy"])
  end

  it "sends signed-in people to the signed-in browse, keeping the filters" do
    sign_in(create(:user))

    get public_board_path(kind: "mock_interviews", tag: "python")

    expect(response).to redirect_to(pair_requests_path(q: { kind_eq: "mock_interviews", tags_name_eq: "python" }))
  end

  it "is linked from the home page and the blog header" do
    get root_path
    expect(response.body).to include(%(href="#{public_board_path}"))

    get blog_path
    expect(response.body).to include(%(href="#{public_board_path}"))
  end

  describe "on kind pages" do
    let(:page) { KindPage.new("mock_interviews") }

    it "shows the latest searches of that kind, linking to the filtered board" do
      create(:pair_request, subject: "Other kind", kind: "code_review")

      get page.path

      section = Nokogiri::HTML(response.body).css("section").find { |s| s.text.include?("Latest mock interview partner searches") }
      expect(section.text).to include("Python buddy")
      expect(section.text).not_to include("Other kind")
      expect(section.css("a").map { |a| a["href"] }).to include(public_board_path(kind: "mock_interviews"))
    end

    it "hides the block when there are none" do
      search.update!(on_public_board: false)

      get page.path

      expect(response.body).not_to include("Latest mock interview partner searches")
    end
  end
end
