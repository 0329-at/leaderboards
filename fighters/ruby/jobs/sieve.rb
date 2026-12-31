def sieve(seed, n)
  top = n + seed % 1000
  crossed = Array.new(top + 1, false)
  total = 0
  2.upto(top) do |i|
    next if crossed[i]

    total = (total * 31 + i) & MASK
    k = i * i
    while k <= top
      crossed[k] = true
      k += i
    end
  end
  total
end
