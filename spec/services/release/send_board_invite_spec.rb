require "rails_helper"

RSpec.describe Release::SendBoardInvite, type: :unit do
  subject(:task) { described_class.new }

  def old_search(user, **attrs) = create(:pair_request, user:, on_public_board: false, **attrs)

  describe "who gets it" do
    let!(:owner) { create(:user).tap { |u| old_search(u, subject: "Old one") } }

    it "is adults with an open search that's off the board" do
      create(:user).tap { |u| create(:pair_request, user: u) } # already on the board
      create(:user).tap { |u| old_search(u).switch_off! }
      create(:user, date_of_birth: 17.years.ago.to_date).tap { |u| old_search(u) }
      create(:user, announcements_opted_out_at: 1.day.ago).tap { |u| old_search(u) }
      create(:user, suspended_at: 1.day.ago).tap { |u| old_search(u) }
      create(:user, confirmed_at: nil).tap { |u| old_search(u) }

      expect(task.recipients).to contain_exactly(owner)
    end

    it "sends each one email, once" do
      expect { task.send_all }.to have_enqueued_mail(LaunchMailer, :board_invite).once
      expect(owner.reload.board_invite_sent_at).to be_present

      expect { task.send_all }.not_to have_enqueued_mail(LaunchMailer, :board_invite)
    end
  end

  describe "the email" do
    it "names the search, links to the user's searches and can be unsubscribed from" do
      user = create(:user, name: "Maya Jones")
      old_search(user, subject: "Python buddy")

      mail = LaunchMailer.with(user:).board_invite

      expect(mail.to).to eq([user.email])
      expect(mail.text_part.body.to_s).to include("Hi Maya,", %("Python buddy"), "/users/pair_requests", "first name", "Unsubscribe")
      expect(mail.html_part.body.to_s).to include("See your searches", "/searches")
      expect(mail.header["List-Unsubscribe"]).to be_present
    end
  end
end
