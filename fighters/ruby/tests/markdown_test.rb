require_relative 'helper'

class MarkdownTest < Minitest::Test
  def test_known_answers
    assert_equal 0xadd0e289, markdown(1, 40)
    assert_equal 0xcea4829b, markdown(9, 40)
    assert_equal 0x2030048c, markdown(2026, 40)
  end
end
