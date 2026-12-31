require "spec"
require "../jobs/json"

describe "json" do
  it "gives the right answers" do
    json(1, 20).should eq 0xf791ede3
    json(9, 20).should eq 0x3b2fa895
    json(2026, 20).should eq 0x23ed4cba
  end
end
