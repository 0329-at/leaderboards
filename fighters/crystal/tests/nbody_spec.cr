require "spec"
require "../jobs/nbody"

describe "nbody" do
  it "gives the right answers" do
    nbody(1, 10).should eq 0x00347cb1
    nbody(9, 10).should eq 0x0034cda5
    nbody(2026, 10).should eq 0x0037d10c
  end
end
