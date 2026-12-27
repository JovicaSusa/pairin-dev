require "rails_helper"

RSpec.describe MockInterviewKit do
  it "gives every question a unique id, text and hint" do
    questions = described_class.types.flat_map(&:questions)

    expect(questions.map(&:id).uniq.size).to eq(questions.size)
    expect(questions).to all(have_attributes(text: be_present, hint: be_present))
  end

  it "splits every type into a 30-minute turn ending with feedback, scored on four criteria" do
    described_class.types.each do |type|
      expect(type.minutes).to eq(30)
      expect(type.phases.last.first).to eq("Feedback")
      expect(type.criteria.size).to eq(4)
    end
  end

  it "finds a question and its type" do
    expect(described_class.question("coding-brackets").type).to eq("coding")
    expect(described_class.question("nope")).to be_nil
    expect(described_class.type("nope")).to be_nil
  end
end
