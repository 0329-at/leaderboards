require_relative 'helper'

class CsvTest < Minitest::Test
  def test_known_answers
    assert_equal 0x1ab336bb, csv(1, 20)
    assert_equal 0x0bbafe57, csv(9, 20)
    assert_equal 0x17b9509d, csv(2026, 20)
  end
end
