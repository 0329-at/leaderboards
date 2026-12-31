require_relative 'helper'

class BigintTest < Minitest::Test
  def test_known_answers
    assert_equal 0xb8b10f3d, bigint(1, 5, 2)
    assert_equal 0x0821646c, bigint(9, 5, 2)
    assert_equal 0x9079bbb2, bigint(2026, 5, 2)
  end
end
