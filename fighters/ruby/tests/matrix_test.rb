require_relative 'helper'

class MatrixTest < Minitest::Test
  def test_known_answers
    assert_equal 0x1937b450, matrix(1, 8)
    assert_equal 0x3716b440, matrix(9, 8)
    assert_equal 0x26c7cb53, matrix(2026, 8)
  end
end
