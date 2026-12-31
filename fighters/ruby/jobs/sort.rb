require_relative 'kit'

Record = Struct.new(:key, :id)

# sort_by may reorder equal records, so the id settles ties.
def sort(seed, n)
  dice = Dice.new(seed)
  records = Array.new(n) { |id| Record.new(dice.roll >> 20, id) }
  records.sort_by { |record| [record.key, record.id] }.reduce(0) do |total, record|
    (total * 31 + (record.id ^ record.key)) & MASK
  end
end
