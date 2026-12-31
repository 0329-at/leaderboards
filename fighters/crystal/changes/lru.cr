require "./kit"

# A Hash remembers the order its keys were added, so the oldest comes first.
class Cache
  @entries = {} of UInt32 => {UInt32, UInt32}

  def initialize(@room : UInt32)
  end

  def get(key, now)
    if entry = @entries.delete(key)
      value, since = entry
      return if now - since >= @room
      @entries[key] = entry
      value
    end
  end

  def put(key, value, now)
    @entries.shift if @entries.size == @room
    @entries[key] = {value, now}
  end
end

def lru(seed : UInt32, room : UInt32, steps : UInt32) : UInt32
  dice = Dice.new(seed)
  cache = Cache.new(room)
  fold(steps.times.map do |now|
    x = dice.roll
    key = (x >> 8) % (room * 2)
    value = cache.get(key, now)
    cache.put(key, x, now) unless value
    value || 1
  end)
end
