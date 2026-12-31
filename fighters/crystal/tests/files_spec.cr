require "spec"
require "../jobs/files"

describe "files" do
  it "gives the right answers" do
    files(1, 20).should eq 0x8540c784
    files(9, 20).should eq 0x49280aa7
    files(2026, 20).should eq 0xf8275eee
  end
end
