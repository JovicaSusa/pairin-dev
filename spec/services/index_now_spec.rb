require "rails_helper"

RSpec.describe IndexNow do
  let(:post) { BlogPost.all.first }
  let(:post_url) { "https://pairin.dev/blog/#{post.slug}" }

  it "serves its key file from the site root" do
    expect(Rails.root.join("public/#{IndexNow::KEY}.txt").read).to eq(IndexNow::KEY)
  end

  describe "#recent_urls" do
    it "lists the blog index and posts from the last week" do
      urls = described_class.new(today: post.last_modified + 3).recent_urls

      expect(urls).to include("https://pairin.dev/blog", post_url)
    end

    it "is empty when no post changed in the last week" do
      newest = BlogPost.all.map(&:last_modified).max

      expect(described_class.new(today: newest + 8).recent_urls).to be_empty
    end
  end

  describe "#all_urls" do
    it "lists every public page in the sitemap" do
      urls = described_class.new.all_urls

      expect(urls).to include("https://pairin.dev/", "https://pairin.dev/blog", post_url,
        "https://pairin.dev/searches", "https://pairin.dev/tools/mock-interview", "https://pairin.dev/tools/interview-feedback",
        "https://pairin.dev/privacy", "https://pairin.dev/terms")
      expect(urls.size).to eq(7 + BlogPost.all.size + KindPage.all.size)
    end
  end

  describe "#submit" do
    it "posts the URLs with the host and key" do
      allow(Net::HTTP).to receive(:post).and_return(instance_double(Net::HTTPResponse, code: "202"))

      result = described_class.new.submit([ post_url ])

      expect(result.status).to eq(202)
      expect(Net::HTTP).to have_received(:post) do |uri, body, headers|
        expect(uri.to_s).to eq("https://api.indexnow.org/indexnow")
        expect(JSON.parse(body)).to eq(
          "host" => "pairin.dev",
          "key" => IndexNow::KEY,
          "keyLocation" => "https://pairin.dev/#{IndexNow::KEY}.txt",
          "urlList" => [ post_url ]
        )
        expect(headers["Content-Type"]).to start_with("application/json")
      end
    end

    it "sends nothing when there are no URLs" do
      allow(Net::HTTP).to receive(:post)

      described_class.new.submit([])

      expect(Net::HTTP).not_to have_received(:post)
    end
  end
end
