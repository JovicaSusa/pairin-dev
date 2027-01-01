require "rails_helper"

RSpec.describe WeeklyEditionMailer do
  describe "#edition" do
    let(:reader) { create(:user, name: "Sam Lee") }
    let(:edition) { WeeklyEdition.start_next!.tap { |e| e.update!(published_at: Time.current) } }

    def post(name, **parts) = edition.posts.create!(user: create(:user, name:), **parts)

    it "shows up to three posts, those with a hard part first, and links to the edition" do
      post("Tom Smith", learned: "Closures")
      post("Maya Jones", learned: "JOINs", hard: "LeetCode mediums")
      post("Ana Ruiz", hard: "Staying consistent")
      post("Kai Chen", learned: "Git rebase")

      mail = described_class.with(user: reader, edition:).edition

      expect(mail.subject).to eq("Week 1: what 4 people learned and found hard")
      expect(mail.reply_to).to eq(["hello@pairin.dev"])
      text = mail.text_part.body.to_s
      expect(text).to include("Hi Sam,", "4 people shared their week", "A few of them:", "Maya", "Hard: LeetCode mediums", "Ana", "Tom", "Read all 4 and reply", "/weekly/1")
      expect(text).not_to include("Kai")
      expect(text.index("Maya")).to be < text.index("Tom")
      expect(mail.header["List-Unsubscribe"].to_s).to include("/unsubscribe/weekly/")
    end

    it "leaves out people the reader blocked, or who blocked them" do
      blocked = create(:user, name: "Blocked Person")
      edition.posts.create!(user: blocked, learned: "Hidden")
      post("Maya Jones", learned: "JOINs")
      reader.block!(blocked)

      text = described_class.with(user: reader, edition:).edition.text_part.body.to_s

      expect(text).to include("1 person shared", "Here's what they wrote:", "Maya", "Read it on Pairin and reply")
      expect(text).not_to include("Blocked")
    end

    it "sends nothing when the reader can't see any post" do
      blocked = create(:user, name: "Blocked Person")
      edition.posts.create!(user: blocked, learned: "Hidden")
      reader.block!(blocked)

      mail = described_class.with(user: reader, edition:).edition

      expect(mail.message).to be_a(ActionMailer::Base::NullMail)
    end
  end
end
