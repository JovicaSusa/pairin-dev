require "rails_helper"

RSpec.describe WeeklyEditionAsk, type: :unit do
  subject(:task) { described_class.new }

  describe "who gets it" do
    let!(:reachable) { create(:user) }

    it "is every confirmed, reachable adult or account with no birth date, never under-18s" do
      no_birthday = create(:user).tap { |u| u.update_columns(date_of_birth: nil) }
      create(:user, date_of_birth: 17.years.ago.to_date)
      create(:user, announcements_opted_out_at: 1.day.ago)
      create(:user, weekly_opted_out_at: 1.day.ago)
      create(:user, suspended_at: 1.day.ago)
      create(:user, confirmed_at: nil)

      expect(task.recipients).to contain_exactly(reachable, no_birthday)
    end

    it "sends each person one email a week" do
      expect { task.send_all }.to have_enqueued_mail(WeeklyEditionMailer, :ask).once
      expect(reachable.reload.weekly_ask_sent_at).to be_present
      expect(task.sent_this_week_count).to eq(1)

      expect { task.send_all }.not_to have_enqueued_mail(WeeklyEditionMailer, :ask)

      travel 7.days do
        expect { task.send_all }.to have_enqueued_mail(WeeklyEditionMailer, :ask).once
      end
    end

    it "sends a batch with a limit" do
      create(:user)

      expect { task.send_all(limit: 1) }.to have_enqueued_mail(WeeklyEditionMailer, :ask).once
      expect(task.recipients.count).to eq(1)
    end
  end

  describe "the email" do
    it "asks both questions, offers private, replies to the founder and can be unsubscribed from" do
      user = create(:user, name: "Maya Jones")

      mail = WeeklyEditionMailer.with(user:).ask

      expect(mail.to).to eq([user.email])
      expect(mail.reply_to).to eq(["hello@pairin.dev"])
      expect(mail.subject).to eq("What did you learn this week, and what was hard?")
      text = mail.text_part.body.to_s
      expect(text).to include("Hi Maya,", "Learned:", "what helped", "Hard:", "first name", %("private"), "Unsubscribe from Learned & hard parts")
      expect(text).to include("/unsubscribe/weekly/")
      expect(mail.html_part.body.to_s).to include("Learned:", "Hard:")
      expect(mail.header["List-Unsubscribe"].to_s).to include("/unsubscribe/weekly/")
    end

    it "says just Hi when there's no name" do
      user = create(:user).tap { |u| u.update_columns(name: nil) }

      expect(WeeklyEditionMailer.with(user:).ask.text_part.body.to_s).to start_with("Hi,")
    end
  end
end
