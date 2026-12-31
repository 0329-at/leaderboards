require_relative 'kit'

def base64(seed, n)
  dice = Dice.new(seed)
  data = Array.new(n) { dice.roll >> 24 }.pack('C*')
  text = [data].pack('m0')
  text.unpack1('m0') == data ? fnv(text) : 0
end
