require "spec"
require "../jobs/trees"

describe "trees" do
  it "gives the right answers" do
    trees(1, 4, 2).should eq 0x1675ebf7
    trees(9, 4, 2).should eq 0x176ad8af
    trees(2026, 4, 2).should eq 0xa72148fc
  end
end
