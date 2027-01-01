require "rails_helper"

RSpec.describe WeeklyEditionMailer do
  describe "#replies_digest" do
    let(:maya) { create(:user, name: "Maya Jones") }
    let(:sam) { create(:user, name: "Sam Lee") }
    let(:edition) { WeeklyEdition.start_next!.tap { |e| e.update!(published_at: Time.current) } }
    let(:mine) { edition.posts.create!(user: maya, learned: "JOINs") }
    let(:toms) { edition.posts.create!(user: create(:user, name: "Tom Smith"), learned: "Closures") }

    it "groups replies by post, says whose post it is, and links to each" do
      a = mine.comments.create!(user: sam, body: "Try a timer")
      b = toms.comments.create!(user: sam, body: "Same here")

      mail = described_class.with(user: maya, comment_ids: [a.id, b.id]).replies_digest
      text = mail.text_part.body.to_s

      expect(mail.subject).to eq("2 new replies in Learned & hard parts")
      expect(text).to include("Hi Maya,", "On your post (Week 1):", "- Sam: Try a timer",
        "On Tom's post, which you replied to (Week 1):", "- Sam: Same here", "/weekly/1#post-#{mine.id}", "/weekly/1#post-#{toms.id}")
      expect(mail.header["List-Unsubscribe"].to_s).to include("/unsubscribe/replies/")
    end

    it "leaves out replies deleted since, and sends nothing if none are left" do
      a = mine.comments.create!(user: sam, body: "Try a timer")
      ids = [a.id]
      a.destroy!

      expect(described_class.with(user: maya, comment_ids: ids).replies_digest.message).to be_a(ActionMailer::Base::NullMail)
    end

    it "leaves out replies by someone now in a block with the reader" do
      a = mine.comments.create!(user: sam, body: "Try a timer")
      maya.block!(sam)

      expect(described_class.with(user: maya, comment_ids: [a.id]).replies_digest.message).to be_a(ActionMailer::Base::NullMail)
    end
  end
end
