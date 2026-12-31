require "base64"
require "./kit"

def base64(seed : UInt32, n : UInt32) : UInt32
  data = Dice.new(seed).bytes(n)
  text = Base64.strict_encode(data)
  Base64.decode(text) == data ? fnv(text) : 0_u32
end
