require_relative 'helper'

class RegexTest < Minitest::Test
  def test_known_answers
    assert_equal 0x87205c18, regex(1, 50)
    assert_equal 0x6b5d1a4e, regex(9, 50)
    assert_equal 0x09eb6b7f, regex(2026, 50)
  end
end
