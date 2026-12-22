require "rails_helper"

RSpec.describe "Home page blog links", type: :request do
  before { get root_path }

  let(:html) { Nokogiri::HTML(response.body) }

  it "links to the blog from the header" do
    expect(html.css("header nav a").map { |a| a["href"] }).to include(blog_path)
  end

  it "shows the three newest posts, newest first, with a link to all posts" do
    section = html.at("#blog")
    newest = BlogPost.all.first(3)

    expect(section.css("li a").map { |a| a["href"] }).to eq(newest.map { |post| blog_post_path(post) })
    expect(section.text).to include(*newest.map(&:title))
    expect(section.css("a").map { |a| a["href"] }).to include(blog_path)
  end
end
