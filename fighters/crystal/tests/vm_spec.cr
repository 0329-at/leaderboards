require "spec"
require "../jobs/vm"

describe "vm" do
  it "gives the right answers" do
    vm(1, 50).should eq 0xdda98940
    vm(9, 50).should eq 0x7d1037e7
    vm(2026, 50).should eq 0x65ab6881
  end
end
