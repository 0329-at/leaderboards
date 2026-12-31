require "spec"
require "../jobs/dates"

describe "dates" do
  it "gives the right answers" do
    dates(1, 20).should eq 0xcf77366d
    dates(9, 20).should eq 0x10e41e19
    dates(2026, 20).should eq 0x02a64521
  end
end
