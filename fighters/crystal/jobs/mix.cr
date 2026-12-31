def mix(x : UInt32, steps : UInt32) : UInt32
  steps.times do |i|
    x = (x ^ (x >> 13)) &* 1597334677
    x = (x ^ (x >> 15)) &+ (i ^ 2654435761_u32)
  end
  x
end
