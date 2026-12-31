require "spec"
require "../jobs/sieve"

describe "sieve" do
  it "gives the right answers" do
    sieve(1, 1000).should eq 0x0e64703d
    sieve(9, 1000).should eq 0xbe299b54
    sieve(2026, 1000).should eq 0x6be20e43
  end
end
