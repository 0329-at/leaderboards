require "digest/sha256"
require "./kit"

def digest(seed : UInt32, n : UInt32, rounds : UInt32) : UInt32
  data = Digest::SHA256.digest(Dice.new(seed).bytes(n))
  rounds.times { data = Digest::SHA256.digest(data) }
  IO::ByteFormat::BigEndian.decode(UInt32, data)
end
