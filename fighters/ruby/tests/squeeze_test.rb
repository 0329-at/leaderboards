require_relative 'helper'

class SqueezeTest < Minitest::Test
  def test_known_answers
    assert_equal 0x49bb9b88, squeeze(1, 200)
    assert_equal 0x5bc7375a, squeeze(9, 200)
    assert_equal 0x42df79ba, squeeze(2026, 200)
  end
end
