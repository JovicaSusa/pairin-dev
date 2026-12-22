require "rails_helper"

RSpec.describe StarterGuide do
  it "has a name and steps for every kind of search" do
    PairRequest::KINDS.each_key do |kind|
      guide = described_class.new(kind)

      expect(guide.title).to start_with("How to start: ")
      expect(guide.steps.size).to be_between(4, 6)
      expect(guide.steps.filter_map { |step| step.dig(:link, :href) }).to all(start_with("https://"))
    end
  end
end
