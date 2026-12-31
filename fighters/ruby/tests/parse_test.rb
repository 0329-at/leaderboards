require_relative 'helper'

class ParseTest < Minitest::Test
  def test_known_answers
    assert_equal 0x918887bd, parse(1, 50, 2)
    assert_equal 0x2f8d9551, parse(9, 50, 2)
    assert_equal 0x8cbe556f, parse(2026, 50, 2)
  end
end
