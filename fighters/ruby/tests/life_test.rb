require_relative 'helper'

class LifeTest < Minitest::Test
  def test_known_answers
    assert_equal 0x63ecb126, life(1, 16, 4)
    assert_equal 0x0d6b5feb, life(9, 16, 4)
    assert_equal 0xcf00c721, life(2026, 16, 4)
  end
end
