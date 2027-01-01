require "rails_helper"

RSpec.describe WeeklyEditionEmailJob, type: :job do
  let(:maya) { create(:user, name: "Maya Jones") }
  let(:edition) do
    WeeklyEdition.start_next!.tap do |e|
      e.posts.create!(user: maya, learned: "JOINs in SQL")
      e.update!(published_at: Time.current)
    end
  end

  it "emails everyone the Friday ask goes to, once per edition" do
    reader = create(:user)
    create(:user, weekly_opted_out_at: 1.day.ago)
    create(:user, date_of_birth: 16.years.ago.to_date)

    expect { described_class.perform_now(edition) }
      .to have_enqueued_mail(WeeklyEditionMailer, :edition).exactly(2).times # maya and the reader
    expect(edition.reload.emailed_at).to be_present

    expect { described_class.perform_now(edition) }.not_to have_enqueued_mail(WeeklyEditionMailer, :edition)
    expect(WeeklyEditionAsk.audience).to include(reader)
  end

  it "sends nothing for an unpublished edition" do
    draft = WeeklyEdition.start_next!

    expect { described_class.perform_now(draft) }.not_to have_enqueued_mail(WeeklyEditionMailer, :edition)
  end

  it "is queued by publishing, and only the first time" do
    draft = WeeklyEdition.start_next!
    draft.posts.create!(user: maya, learned: "x")

    expect { draft.publish! }.to have_enqueued_job(described_class).with(draft)
    expect { draft.publish! }.not_to have_enqueued_job(described_class)
  end
end
