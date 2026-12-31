require "spec"
require "../jobs/regex"

describe "regex" do
  it "gives the right answers" do
    regex(1, 50).should eq 0x87205c18
    regex(9, 50).should eq 0x6b5d1a4e
    regex(2026, 50).should eq 0x09eb6b7f
  end
end
