require_relative 'helper'

class Base64Test < Minitest::Test
  def test_known_answers
    assert_equal 0x591991d7, base64(1, 100)
    assert_equal 0xf282c169, base64(9, 100)
    assert_equal 0x0cf7e580, base64(2026, 100)
  end
end
