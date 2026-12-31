require "spec"
require "../jobs/squeeze"

describe "squeeze" do
  it "gives the right answers" do
    squeeze(1, 200).should eq 0x49bb9b88
    squeeze(9, 200).should eq 0x5bc7375a
    squeeze(2026, 200).should eq 0x42df79ba
  end
end
