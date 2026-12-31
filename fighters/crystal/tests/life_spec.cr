require "spec"
require "../jobs/life"

describe "life" do
  it "gives the right answers" do
    life(1, 16, 4).should eq 0x63ecb126
    life(9, 16, 4).should eq 0x0d6b5feb
    life(2026, 16, 4).should eq 0xcf00c721
  end
end
