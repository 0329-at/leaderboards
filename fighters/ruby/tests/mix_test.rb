require_relative 'helper'

class MixTest < Minitest::Test
  def test_known_answers
    assert_equal 0x18d7f22c, mix(1, 50)
    assert_equal 0xa3033a3c, mix(9, 50)
    assert_equal 0x8ba33c0d, mix(2026, 50)
  end
end
