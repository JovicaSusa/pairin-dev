require "rails_helper"

RSpec.describe "TinyLaunch badge", type: :request do
  it "links to tinylaunch.com from the home page header, without nofollow" do
    get root_path

    link = Nokogiri::HTML(response.body).at('header a[href="https://tinylaunch.com"]')
    expect(link).to be_present
    expect(link["rel"].to_s).not_to include("nofollow")
    expect(link.at("img")["src"]).to eq("https://tinylaunch.com/tinylaunch_badge_1.svg")
  end
end
