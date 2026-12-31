require "spec"
require "../jobs/markdown"

describe "markdown" do
  it "gives the right answers" do
    markdown(1, 40).should eq 0xadd0e289
    markdown(9, 40).should eq 0xcea4829b
    markdown(2026, 40).should eq 0x2030048c
  end
end
