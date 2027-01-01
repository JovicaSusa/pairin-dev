# Tells Bing (and the other IndexNow engines) about new or changed pages, so
# they don't wait for the next sitemap crawl. Run after each deploy:
# bin/rails index_now:ping. The key is public on purpose: it is served from
# public/<KEY>.txt, which is how the engines check the site is ours.
require "net/http"

class IndexNow
  KEY = "bbca404261df9084780306d1eb54da4c"
  ENDPOINT = URI("https://api.indexnow.org/indexnow")
  RECENT = 7.days

  Result = Data.define(:urls, :status)

  def initialize(host: ApplicationController::CANONICAL_HOST, today: Date.current)
    @host = host
    @today = today
  end

  # Posts dated or updated in the last week, and the blog index with them.
  def recent_urls
    posts = BlogPost.all.select { |post| post.last_modified >= @today - RECENT }
    return [] if posts.empty?

    [ url(routes.blog_path), *posts.map { |post| url(routes.blog_post_path(post)) } ]
  end

  # Every public page, as in the sitemap. For a one-off first submission.
  def all_urls
    [
      url("/"),
      url(routes.blog_path),
      *BlogPost.all.map { |post| url(routes.blog_post_path(post)) },
      *KindPage.all.map { |page| url(page.path) },
      url(routes.public_board_path),
      url(routes.mock_interview_tool_path),
      url(routes.interview_feedback_tool_path),
      url(routes.privacy_path),
      url(routes.terms_path)
    ]
  end

  # Returns the HTTP status; 200 and 202 both mean accepted.
  def submit(urls)
    return Result.new(urls:, status: nil) if urls.empty?

    body = { host: @host, key: KEY, keyLocation: url("/#{KEY}.txt"), urlList: urls }.to_json
    response = Net::HTTP.post(ENDPOINT, body, "Content-Type" => "application/json; charset=utf-8")
    Result.new(urls:, status: response.code.to_i)
  end

  private

  def url(path) = "https://#{@host}#{path}"

  def routes = Rails.application.routes.url_helpers
end
