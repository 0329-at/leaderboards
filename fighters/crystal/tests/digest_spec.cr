require "spec"
require "../jobs/digest"

describe "digest" do
  it "gives the right answers" do
    digest(1, 100, 3).should eq 0x096af1d8
    digest(9, 100, 3).should eq 0x26031f4c
    digest(2026, 100, 3).should eq 0xe3742221
  end
end
