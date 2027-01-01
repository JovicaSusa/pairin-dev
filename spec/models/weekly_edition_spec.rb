require "rails_helper"

RSpec.describe WeeklyEdition do
  it "numbers editions in order, starting unpublished" do
    first = described_class.start_next!
    second = described_class.start_next!

    expect([first.number, second.number]).to eq([1, 2])
    expect(second.title).to eq("Week 2 · Learned & hard parts")
    expect(second).not_to be_published
    expect(described_class.published).to be_empty
  end

  it "allows one post per person, with learned, hard or both" do
    edition = described_class.start_next!
    user = create(:user)

    expect(edition.posts.new(user:, learned: " ", hard: nil)).not_to be_valid
    edition.posts.create!(user:, hard: "Recursion")
    expect(edition.posts.new(user:, learned: "Again")).not_to be_valid
    expect(described_class.start_next!.posts.new(user:, learned: "Next week")).to be_valid
  end

  it "goes with its posts, and a user's posts go with the user" do
    edition = described_class.start_next!
    user = create(:user)
    edition.posts.create!(user:, learned: "JOINs")

    expect { user.destroy }.to change(WeeklyPost, :count).by(-1)
  end
end
