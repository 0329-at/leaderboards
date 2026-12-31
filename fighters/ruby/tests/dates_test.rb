require_relative 'helper'

class DatesTest < Minitest::Test
  def test_known_answers
    assert_equal 0xcf77366d, dates(1, 20)
    assert_equal 0x10e41e19, dates(9, 20)
    assert_equal 0x02a64521, dates(2026, 20)
  end
end
