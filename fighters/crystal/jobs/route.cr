require "./kit"

# The standard library has no priority queue, so this is a binary heap.
class Heap(T)
  @items = [] of T

  def push(item : T)
    i = @items.size
    @items << item
    while i > 0 && item < @items[up = (i - 1) // 2]
      @items[i] = @items[up]
      i = up
    end
    @items[i] = item
  end

  def pop? : T?
    return unless last = @items.pop?
    return last unless first = @items.first?
    i = 0
    while (down = 2 * i + 1) < @items.size
      down += 1 if down + 1 < @items.size && @items[down + 1] < @items[down]
      break if last <= @items[down]
      @items[i] = @items[down]
      i = down
    end
    @items[i] = last
    first
  end
end

def route(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  roads = Array.new(n) do |i|
    Array.new(4) { {dice.roll % n, (dice.roll >> 24) + 1} } << {(i.to_u32 + 1) % n, 200_u32}
  end
  best = Array.new(n, UInt32::MAX)
  best[0] = 0
  queue = Heap({UInt32, UInt32}).new
  queue.push({0_u32, 0_u32})
  while stop = queue.pop?
    far, at = stop
    next if far > best[at]
    roads[at].each do |to, cost|
      if far + cost < best[to]
        best[to] = far + cost
        queue.push({far + cost, to})
      end
    end
  end
  fold(best)
end
