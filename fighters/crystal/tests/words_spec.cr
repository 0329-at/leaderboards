require "spec"
require "../jobs/words"

describe "words" do
  it "gives the right answers" do
    words(1, 100).should eq 0x2cf3dbba
    words(9, 100).should eq 0xb3284208
    words(2026, 100).should eq 0xd96834a6
  end
end
