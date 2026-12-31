require "spec"
require "../jobs/matrix"

describe "matrix" do
  it "gives the right answers" do
    matrix(1, 8).should eq 0x1937b450
    matrix(9, 8).should eq 0x3716b440
    matrix(2026, 8).should eq 0x26c7cb53
  end
end
