require_relative 'helper'

class SnapshotsTest < Minitest::Test
  def test_known_answers
    assert_equal 0xe171b969, snapshots(1, 50)
    assert_equal 0x099ec980, snapshots(9, 50)
    assert_equal 0x1c7081bd, snapshots(2026, 50)
  end
end
