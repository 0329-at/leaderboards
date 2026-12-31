require "csv"
require "./kit"

CITIES = %w[cairo lima oslo tokyo]

def table(dice, n)
  CSV.build do |csv|
    csv.row "city", "note", "amount"
    n.times do
      city = CITIES[dice.roll >> 30]
      quoted = dice.roll >> 31 == 1
      note = dice.word
      note += %(, "#{dice.word}") if quoted
      csv.row city, note, dice.roll >> 20
    end
  end
end

def csv(seed : UInt32, n : UInt32) : UInt32
  sums = Hash(String, Int32).new(0)
  CSV.new(table(Dice.new(seed), n), headers: true) do |row|
    sums[row["city"]] += row["amount"].to_i + row["note"].size
  end
  fold(CITIES.map { |city| sums[city] })
end
