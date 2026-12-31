require "./kit"

record Entry, key : UInt32, id : Int32

def sort(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  entries = Array.new(n) { |id| Entry.new(dice.roll >> 20, id) }
  entries.reverse!.sort_by!(&.key)
  fold(entries.map { |entry| entry.key ^ entry.id })
end
