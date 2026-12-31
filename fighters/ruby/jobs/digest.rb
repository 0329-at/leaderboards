require 'digest'
require_relative 'kit'

def digest(seed, n, rounds)
  dice = Dice.new(seed)
  data = Digest::SHA256.digest(Array.new(n) { dice.roll >> 24 }.pack('C*'))
  rounds.times { data = Digest::SHA256.digest(data) }
  data.unpack1('N') #: Integer
end
