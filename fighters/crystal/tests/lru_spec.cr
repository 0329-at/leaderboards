require "spec"
require "../jobs/lru"

describe "lru" do
  it "gives the right answers" do
    lru(1, 10, 200).should eq 0xf352ff62
    lru(9, 10, 200).should eq 0x8b90ff8e
    lru(2026, 10, 200).should eq 0x72c6d165
  end
end
