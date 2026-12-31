require "spec"
require "../jobs/parse"

describe "parse" do
  it "gives the right answers" do
    parse(1, 50, 2).should eq 0x918887bd
    parse(9, 50, 2).should eq 0x2f8d9551
    parse(2026, 50, 2).should eq 0x8cbe556f
  end
end
