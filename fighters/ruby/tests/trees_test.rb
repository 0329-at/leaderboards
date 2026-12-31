require_relative 'helper'

class TreesTest < Minitest::Test
  def test_known_answers
    assert_equal 0x1675ebf7, trees(1, 4, 2)
    assert_equal 0x176ad8af, trees(9, 4, 2)
    assert_equal 0xa72148fc, trees(2026, 4, 2)
  end
end
