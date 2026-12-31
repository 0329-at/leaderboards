require_relative 'helper'

class VmTest < Minitest::Test
  def test_known_answers
    assert_equal 0xdda98940, vm(1, 50)
    assert_equal 0x7d1037e7, vm(9, 50)
    assert_equal 0x65ab6881, vm(2026, 50)
  end
end
