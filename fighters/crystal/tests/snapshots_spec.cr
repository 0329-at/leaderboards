require "spec"
require "../jobs/snapshots"

describe "snapshots" do
  it "gives the right answers" do
    snapshots(1, 50).should eq 0xe171b969
    snapshots(9, 50).should eq 0x099ec980
    snapshots(2026, 50).should eq 0x1c7081bd
  end
end
