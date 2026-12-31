require_relative 'helper'

class WordsTest < Minitest::Test
  def test_known_answers
    assert_equal 0x2cf3dbba, words(1, 100)
    assert_equal 0xb3284208, words(9, 100)
    assert_equal 0xd96834a6, words(2026, 100)
  end
end
