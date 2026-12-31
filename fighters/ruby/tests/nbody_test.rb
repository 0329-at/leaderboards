require_relative 'helper'

class NbodyTest < Minitest::Test
  def test_known_answers
    assert_in_delta 0x00347cb1, nbody(1, 10), 1
    assert_in_delta 0x0034cda5, nbody(9, 10), 1
    assert_in_delta 0x0037d10c, nbody(2026, 10), 1
  end
end
