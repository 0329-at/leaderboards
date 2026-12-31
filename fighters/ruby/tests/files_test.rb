require_relative 'helper'

class FilesTest < Minitest::Test
  def test_known_answers
    assert_equal 0x8540c784, files(1, 20)
    assert_equal 0x49280aa7, files(9, 20)
    assert_equal 0xf8275eee, files(2026, 20)
  end
end
