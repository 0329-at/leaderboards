require "spec"
require "../jobs/sort"

describe "sort" do
  it "gives the right answers" do
    sort(1, 100).should eq 0x4469fb69
    sort(9, 100).should eq 0xf1ab87d8
    sort(2026, 100).should eq 0xd0eca2f6
  end
end
