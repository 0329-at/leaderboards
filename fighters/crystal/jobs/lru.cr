require "./kit"

# A Hash remembers the order its keys were added, so the oldest comes first.
class Cache
  @entries = {} of UInt32 => UInt32

  def initialize(@room : UInt32)
  end

  def get(key)
    if value = @entries.delete(key)
      @entries[key] = value
    end
  end

  def put(key, value)
    @entries.shift if @entries.size == @room
    @entries[key] = value
  end
end

def lru(seed : UInt32, room : UInt32, steps : UInt32) : UInt32
  dice = Dice.new(seed)
  cache = Cache.new(room)
  fold(steps.times.map do
    x = dice.roll
    key = (x >> 8) % (room * 2)
    value = cache.get(key)
    cache.put(key, x) unless value
    value || 1
  end)
end
