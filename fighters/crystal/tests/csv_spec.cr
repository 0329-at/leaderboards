require "spec"
require "../jobs/csv"

describe "csv" do
  it "gives the right answers" do
    csv(1, 20).should eq 0x1ab336bb
    csv(9, 20).should eq 0x0bbafe57
    csv(2026, 20).should eq 0x17b9509d
  end
end
