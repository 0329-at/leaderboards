require_relative 'helper'

class JsonTest < Minitest::Test
  def test_known_answers
    assert_equal 0xf791ede3, json(1, 20)
    assert_equal 0x3b2fa895, json(9, 20)
    assert_equal 0x23ed4cba, json(2026, 20)
  end
end
