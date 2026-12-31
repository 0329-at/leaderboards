require_relative 'kit'

# A Hash remembers the order its keys were added, so the oldest comes first.
class Cache
  def initialize(room)
    @room = room
    @entries = {}
  end

  def get(key)
    value = @entries.delete(key)
    @entries[key] = value if value
  end

  def put(key, value)
    @entries.shift if @entries.size == @room
    @entries[key] = value
  end
end

def lru(seed, room, steps)
  dice = Dice.new(seed)
  cache = Cache.new(room)
  total = 0
  steps.times do
    x = dice.roll
    key = (x >> 8) % (room * 2)
    value = cache.get(key)
    cache.put(key, x) unless value
    total = (total * 31 + (value || 1)) & MASK
  end
  total
end
