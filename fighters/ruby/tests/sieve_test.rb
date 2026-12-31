require_relative 'helper'

class SieveTest < Minitest::Test
  def test_known_answers
    assert_equal 0x0e64703d, sieve(1, 1000)
    assert_equal 0xbe299b54, sieve(9, 1000)
    assert_equal 0x6be20e43, sieve(2026, 1000)
  end
end
