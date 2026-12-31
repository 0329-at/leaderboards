require "spec"
require "../jobs/route"

describe "route" do
  it "gives the right answers" do
    route(1, 50).should eq 0x0121baa8
    route(9, 50).should eq 0x40d3c8e8
    route(2026, 50).should eq 0x5f766293
  end
end
