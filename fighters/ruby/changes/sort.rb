require_relative 'kit'

Record = Struct.new(:key, :id)

def sort(seed, n)
  dice = Dice.new(seed)
  records = Array.new(n) { |id| Record.new(dice.roll >> 20, id) }
  records.sort_by { |record| [record.key, -record.id] }.reduce(0) do |total, record|
    (total * 31 + (record.id ^ record.key)) & MASK
  end
end
