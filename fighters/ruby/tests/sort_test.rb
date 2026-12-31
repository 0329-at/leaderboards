require_relative 'helper'

class SortTest < Minitest::Test
  def test_known_answers
    assert_equal 0x4469fb69, sort(1, 100)
    assert_equal 0xf1ab87d8, sort(9, 100)
    assert_equal 0xd0eca2f6, sort(2026, 100)
  end
end
