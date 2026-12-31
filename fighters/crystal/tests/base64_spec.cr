require "spec"
require "../jobs/base64"

describe "base64" do
  it "gives the right answers" do
    base64(1, 100).should eq 0x591991d7
    base64(9, 100).should eq 0xf282c169
    base64(2026, 100).should eq 0x0cf7e580
  end
end
