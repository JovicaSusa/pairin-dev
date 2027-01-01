require "rails_helper"

RSpec.describe WeeklyRepliesDigestJob, type: :job do
  let(:maya) { create(:user, name: "Maya Jones") }
  let(:sam) { create(:user, name: "Sam Lee") }
  let(:tom) { create(:user, name: "Tom Smith") }
  let(:edition) { WeeklyEdition.start_next!.tap { |e| e.update!(published_at: Time.current) } }
  let(:post_record) { edition.posts.create!(user: maya, learned: "JOINs", hard: "LeetCode mediums") }

  before { ActiveJob::Base.queue_adapter.enqueued_jobs.clear }

  def reply(user, body, at: 1.hour.ago) = post_record.comments.create!(user:, body:, created_at: at)
  def digests = ActiveJob::Base.queue_adapter.enqueued_jobs.select { |job| job["arguments"][1] == "replies_digest" }
  def digest_for(user) = digests.find { |job| job["arguments"][3]["params"]["user"]["_aj_globalid"].end_with?("/#{user.id}") }

  it "tells the poster and earlier repliers, never the author of a reply" do
    first = reply(sam, "Try a timer", at: 3.hours.ago)
    second = reply(tom, "Same here", at: 2.hours.ago)

    described_class.perform_now

    expect(digests.size).to eq(2)
    expect(digest_for(maya)["arguments"][3]["params"]["comment_ids"]).to eq([first.id, second.id])
    expect(digest_for(sam)["arguments"][3]["params"]["comment_ids"]).to eq([second.id]) # not their own
    expect(digest_for(tom)).to be_nil # replied last, nobody after them
  end

  it "sends nothing on quiet days, or about older replies" do
    reply(sam, "Old", at: 2.days.ago)

    described_class.perform_now

    expect(digests).to be_empty
  end

  it "doesn't tell the poster about their own reply" do
    reply(maya, "Any tips?")

    described_class.perform_now

    expect(digests).to be_empty
  end

  it "skips people who opted out, and anyone in a block with the replier" do
    reply(sam, "Try a timer", at: 3.hours.ago)
    reply(tom, "Rude", at: 2.hours.ago)
    sam.update_columns(replies_opted_out_at: 1.day.ago)
    maya.block!(tom)

    described_class.perform_now

    expect(digests.size).to eq(1)
    expect(digest_for(maya)["arguments"][3]["params"]["comment_ids"]).to eq([post_record.comments.find_by(user: sam).id])
  end

  it "is scheduled for 16:00 every day" do
    config = YAML.load_file(Rails.root.join("config/recurring.yml"), aliases: true)

    expect(config.dig("production", "send_weekly_replies_digest")).to eq("class" => "WeeklyRepliesDigestJob", "schedule" => "at 4pm every day")
  end
end
