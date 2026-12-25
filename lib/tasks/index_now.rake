namespace :index_now do
  desc "Tell Bing about blog posts from the last week. ALL=1 sends every public page instead."
  task ping: :environment do
    index_now = IndexNow.new
    urls = ENV["ALL"] == "1" ? index_now.all_urls : index_now.recent_urls

    if urls.empty?
      puts "IndexNow: no posts from the last week, nothing sent."
      next
    end

    result = index_now.submit(urls)
    puts "IndexNow: sent #{urls.size} URLs, got HTTP #{result.status}."
    urls.each { |url| puts "  #{url}" }
  rescue StandardError => e
    # A deploy shouldn't fail because a search engine is down.
    puts "IndexNow: not sent (#{e.class}: #{e.message})."
  end
end
