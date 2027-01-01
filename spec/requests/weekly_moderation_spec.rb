require "rails_helper"

RSpec.describe "Moderating Learned & hard parts", type: :request do
  let(:reader) { create(:user, name: "Sam Lee") }
  let(:maya) { create(:user, name: "Maya Jones") }
  let(:tom) { create(:user, name: "Tom Smith") }
  let(:edition) { WeeklyEdition.start_next!.tap { |e| e.update!(published_at: Time.current) } }
  let!(:post_record) { edition.posts.create!(user: maya, learned: "JOINs", hard: "LeetCode mediums") }
  let!(:comment) { post_record.comments.create!(user: tom, body: "Rude reply") }

  def props = JSON.parse(Nokogiri::HTML(response.body).at("#app")["data-page"])["props"]

  describe "reporting" do
    before { sign_in reader }

    it "emails a report about a reply, with who and what" do
      expect {
        post report_weekly_edition_post_comment_path(edition, post_record, comment), params: { reason: "  It's insulting " }
      }.to have_enqueued_mail(ReportMailer, :weekly_report)
        .with(params: { reporter: reader, reason: "It's insulting", post: post_record, comment: }, args: [])

      expect(response).to redirect_to(weekly_edition_path(edition, anchor: "post-#{post_record.id}"))
      expect(flash[:notice]).to eq("Thanks for telling us. We'll look into it.")
    end

    it "emails a report about a post" do
      expect {
        post report_weekly_edition_post_path(edition, post_record), params: { reason: "Spam" }
      }.to have_enqueued_mail(ReportMailer, :weekly_report)
        .with(params: { reporter: reader, reason: "Spam", post: post_record, comment: nil }, args: [])
    end

    it "asks for a reason" do
      expect {
        post report_weekly_edition_post_path(edition, post_record), params: { reason: " " }
      }.not_to have_enqueued_mail(ReportMailer, :weekly_report)

      follow_redirect!
      expect(props.dig("errors", "report")).to eq("Please say what's wrong")
    end

    it "can't report in an unpublished edition" do
      draft = WeeklyEdition.start_next!
      draft_post = draft.posts.create!(user: maya, learned: "x")

      post report_weekly_edition_post_path(draft, draft_post), params: { reason: "Spam" }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "the report email" do
    it "says who reported whom, why, and links to the post" do
      mail = ReportMailer.with(reporter: reader, reason: "It's insulting", post: post_record, comment:).weekly_report
      body = mail.body.to_s

      expect(mail.to).to eq(["reports@pairin.dev"])
      expect(mail.subject).to eq("Report: reply in Week 1 · Learned & hard parts")
      expect(body).to include(reader.email, tom.email, "It&#39;s insulting", "Rude reply", "/weekly/1#post-#{post_record.id}")
    end
  end

  describe "deleting as an admin" do
    let(:admin) { create(:user, admin: true) }

    before { sign_in admin }

    it "shows the admin delete buttons" do
      get weekly_edition_path(edition)

      expect(props["canModerate"]).to be(true)
    end

    it "deletes anyone's reply" do
      delete weekly_edition_post_comment_path(edition, post_record, comment)

      expect(WeeklyComment.exists?(comment.id)).to be(false)
    end

    it "deletes anyone's post, with its replies" do
      delete weekly_edition_post_path(edition, post_record)

      expect(WeeklyPost.exists?(post_record.id)).to be(false)
      expect(WeeklyComment.exists?(comment.id)).to be(false)
      expect(flash[:notice]).to eq("Maya's post is deleted.")
    end
  end

  it "doesn't show admin delete buttons to members" do
    sign_in reader

    get weekly_edition_path(edition)

    expect(props["canModerate"]).to be(false)
  end

  describe "the daily summary for admins" do
    let!(:admin) { create(:user, admin: true) }

    it "sends the last day's replies to each admin" do
      travel 2.days do
        post_record.comments.create!(user: reader, body: "Try a timer")

        expect { WeeklyCommentSummaryJob.perform_now }
          .to have_enqueued_mail(WeeklyEditionMailer, :comment_summary).once
      end
    end

    it "sends nothing on days without new replies" do
      travel 2.days do
        expect { WeeklyCommentSummaryJob.perform_now }.not_to have_enqueued_mail(WeeklyEditionMailer, :comment_summary)
      end
    end

    it "lists each reply under its post, with a link" do
      mail = WeeklyEditionMailer.with(admin:, comment_ids: [comment.id]).comment_summary
      text = mail.body.to_s

      expect(mail.to).to eq([admin.email])
      expect(mail.subject).to eq("Learned & hard parts: 1 new reply in the last day")
      expect(text).to include("On #{maya.display_name}'s post, Week 1", "/weekly/1#post-#{post_record.id}", "#{tom.display_name} (user #{tom.id}): Rude reply")
    end
  end
end
