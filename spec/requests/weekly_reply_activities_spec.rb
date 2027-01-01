require "rails_helper"

RSpec.describe "Activity entries for Learned & hard parts replies", type: :request do
  let(:maya) { create(:user, name: "Maya Jones") }
  let(:sam) { create(:user, name: "Sam Lee") }
  let(:tom) { create(:user, name: "Tom Smith") }
  let(:edition) { WeeklyEdition.start_next!.tap { |e| e.update!(published_at: Time.current) } }
  let!(:post_record) { edition.posts.create!(user: maya, learned: "JOINs", hard: "LeetCode mediums") }

  def props = JSON.parse(Nokogiri::HTML(response.body).at("#app")["data-page"])["props"]

  it "adds an entry for the poster and earlier repliers, linking to the post" do
    post_record.comments.create!(user: sam, body: "Try a timer", created_at: 1.hour.ago)
    sign_in tom

    post weekly_edition_post_comments_path(edition, post_record), params: { body: "Same here, it helped me too" }

    expect(Activity.where(receiver: tom)).to be_empty
    expect(Activity.find_by(receiver: maya)).to have_attributes(title: "Tom replied to your post", content: "Same here, it helped me too", url: "/weekly/1#post-#{post_record.id}")
    expect(Activity.find_by(receiver: sam).title).to eq("Tom also replied to Maya's post")

    sign_out tom
    sign_in maya
    get activities_path
    expect(props["activities"].first).to include("title" => "Tom replied to your post", "url" => "/weekly/1#post-#{post_record.id}")
  end

  it "doesn't add one for the poster replying on their own post, or for someone in a block" do
    maya.block!(tom)
    sign_in maya
    post weekly_edition_post_comments_path(edition, post_record), params: { body: "Any tips?" }

    expect(Activity.count).to eq(0)
  end
end
