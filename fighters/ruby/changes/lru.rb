require_relative 'kit'

# A Hash remembers the order its keys were added, so the oldest comes first.
class Cache
  def initialize(room)
    @room = room
    @entries = {}
  end

  def get(key, now)
    value, since = @entries.delete(key)
    return if value.nil? || now - since >= @room

    @entries[key] = [value, since]
    value
  end

  def put(key, value, now)
    @entries.shift if @entries.size == @room
    @entries[key] = [value, now]
  end
end

def lru(seed, room, steps)
  dice = Dice.new(seed)
  cache = Cache.new(room)
  total = 0
  steps.times do |now|
    x = dice.roll
    key = (x >> 8) % (room * 2)
    value = cache.get(key, now)
    cache.put(key, x, now) unless value
    total = (total * 31 + (value || 1)) & MASK
  end
  total
end
