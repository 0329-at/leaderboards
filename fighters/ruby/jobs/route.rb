require_relative 'kit'

# The standard library has no priority queue, so this is a binary heap of [far, at].
class Heap
  def initialize
    @items = []
  end

  def empty?
    @items.empty?
  end

  def push(item)
    i = @items.size
    while i.positive? && item[0] < @items[up = (i - 1) / 2][0]
      @items[i] = @items[up]
      i = up
    end
    @items[i] = item
  end

  def pop
    first = @items[0]
    last = @items.pop
    size = @items.size
    return first if last.nil? || size.zero?

    i = 0
    while (down = 2 * i + 1) < size
      down += 1 if down + 1 < size && @items[down + 1][0] < @items[down][0]
      break if @items[down][0] >= last[0]

      @items[i] = @items[down]
      i = down
    end
    @items[i] = last
    first
  end
end

def route(seed, n)
  dice = Dice.new(seed)
  roads = Array.new(n) { |i| Array.new(4) { [dice.roll % n, 1 + (dice.roll >> 24)] } << [(i + 1) % n, 200] } #: Array[Array[[Integer, Integer]]]
  best = Array.new(n, MASK) # farther than any road goes
  best[0] = 0
  queue = Heap.new
  queue.push([0, 0])
  until queue.empty?
    far, at = queue.pop
    next if far > best[at]

    roads[at].each do |to, cost|
      next unless far + cost < best[to]

      best[to] = far + cost
      queue.push([far + cost, to])
    end
  end
  best.reduce { |total, far| (total * 31 + far) & MASK }
end
