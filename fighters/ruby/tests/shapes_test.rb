require_relative 'helper'

class ShapesTest < Minitest::Test
  def test_known_answers
    assert_equal 0xe1c9c808, shapes(1, 2000)
    assert_equal 0xf7de4a34, shapes(9, 2000)
    assert_equal 0x76c67dff, shapes(2026, 2000)
  end
end
