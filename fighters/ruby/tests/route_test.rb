require_relative 'helper'

class RouteTest < Minitest::Test
  def test_known_answers
    assert_equal 0x0121baa8, route(1, 50)
    assert_equal 0x40d3c8e8, route(9, 50)
    assert_equal 0x5f766293, route(2026, 50)
  end
end
