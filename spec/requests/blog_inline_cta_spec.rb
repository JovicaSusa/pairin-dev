require "rails_helper"

RSpec.describe "Blog in-post prompt", type: :request do
  let(:html) { Nokogiri::HTML(response.body) }
  let(:prompt) { html.at('article aside[aria-label="Find a partner on Pairin"]') }

  it "sits just before the post's second section, linking to signup with the post as ref" do
    get blog_post_path("how-to-find-a-coding-buddy")

    headings = html.css("article h2")
    expect(prompt.next_element.at("h2")).to eq(headings[1])
    expect(prompt.text).to include("Looking for someone to learn with?")
    expect(prompt.at("a")["href"]).to eq(new_user_registration_path(ref: "blog-how-to-find-a-coding-buddy"))
  end

  it "matches the post's kind of partner" do
    get blog_post_path("how-to-find-a-mock-interview-partner")

    expect(prompt.text).to include("Looking for a mock interview partner?")
  end

  it "takes a signed-in reader straight to a new search of that kind" do
    sign_in(create(:user))

    get blog_post_path("how-to-find-a-mock-interview-partner")

    expect(prompt.at("a")["href"]).to eq(new_users_pair_request_path(kind: "mock_interviews", ref: "blog-how-to-find-a-mock-interview-partner"))
  end

  it "is the only Pairin box on a post, shown as a button" do
    get blog_post_path("how-to-find-a-coding-buddy")

    expect(html.css("main aside").size).to eq(1)
    expect(prompt.at("a").text).to include("Find a partner")
    expect(prompt.at("a")["class"]).to include("bg-purple")
  end

  it "points the post's closing Pairin link to signup, tagged as the end of the post" do
    get blog_post_path("how-to-find-a-coding-buddy")

    links = html.css("article a").map { |a| a["href"] }
    expect(links).to include(new_user_registration_path(ref: "blog-how-to-find-a-coding-buddy-end"))
  end

  it "keeps every post's text, just split around the prompt" do
    BlogPost.all.each do |post|
      expect(post.html_parts.compact.join).to eq(post.html)
    end
  end

  it "has a question that reads well for every kind" do
    helper = Object.new.extend(BlogHelper)

    PairRequest::KINDS.each_key do |kind|
      post = BlogPost.new(slug: "x", title: "x", description: "x", date: Date.current, body: "x", kind:)

      expect(helper.blog_prompt_question(post)).to match(/\ALooking for (someone to [a-z ]+|an? [a-z ]+ partner)\?\z/)
    end
  end

  it "refuses a post with a kind that doesn't exist" do
    expect { BlogPost.new(slug: "x", title: "x", description: "x", date: Date.current, body: "x", kind: "mentoring") }
      .to raise_error(ArgumentError, /unknown kind/)
  end
end
