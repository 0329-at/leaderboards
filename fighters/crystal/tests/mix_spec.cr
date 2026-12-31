require "spec"
require "../jobs/mix"

describe "mix" do
  it "gives the right answers" do
    mix(1, 50).should eq 0x18d7f22c
    mix(9, 50).should eq 0xa3033a3c
    mix(2026, 50).should eq 0x8ba33c0d
  end
end
