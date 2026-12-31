require "spec"
require "../jobs/bigint"

describe "bigint" do
  it "gives the right answers" do
    bigint(1, 5, 2).should eq 0xb8b10f3d
    bigint(9, 5, 2).should eq 0x0821646c
    bigint(2026, 5, 2).should eq 0x9079bbb2
  end
end
