def mix(x, steps)
  i = 0
  while i < steps
    x = ((x ^ (x >> 13)) * 1597334677) & MASK
    x = ((x ^ (x >> 15)) + (i ^ 2654435761)) & MASK
    i += 1
  end
  x
end
