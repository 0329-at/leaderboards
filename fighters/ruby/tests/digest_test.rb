require_relative 'helper'

class DigestTest < Minitest::Test
  def test_known_answers
    assert_equal 0x096af1d8, digest(1, 100, 3)
    assert_equal 0x26031f4c, digest(9, 100, 3)
    assert_equal 0xe3742221, digest(2026, 100, 3)
  end
end
