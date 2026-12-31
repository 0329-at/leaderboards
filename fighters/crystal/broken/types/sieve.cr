require "./kit"

def sieve(seed : UInt32, n : UInt32) : UInt32
  top = n + seed % 1000
  crossed = Array.new(top + 1, false)
  total = 0_u32
  (2_u32..top).each do |i|
    next if crossed[i]
    total = total &* 31 &+ "i"
    (i.to_u64 * i).step(to: top, by: i) { |k| crossed[k] = true }
  end
  total
end
