require 'csv'
require_relative 'kit'

CITIES = %w[cairo lima oslo tokyo].freeze

def table(dice, n)
  CSV.generate do |out|
    out << %w[city note amount]
    n.times do
      city = CITIES[dice.roll >> 30]
      quoted = dice.roll >> 31 == 1
      note = dice.word
      note << ", \"#{dice.word}\"" if quoted
      amount = dice.roll >> 20
      out << [city, note, (dice.roll >> 29).zero? ? 'n/a' : amount]
    end
  end
end

# A row's fields are untyped in the csv library's own signatures.
def csv(seed, n)
  sums = Hash.new(0) #: Hash[String, Integer]
  bad = [] #: Array[Integer]
  CSV.new(table(Dice.new(seed), n), headers: true).each.with_index(1) do |row, number|
    amount = Integer(row['amount'], exception: false)
    if amount
      sums[row['city']] += amount + row['note'].size
    else
      bad << number
    end
  end
  [*CITIES.map { |city| sums[city] }, *bad].reduce(0) { |total, number| (total * 31 + number) & MASK }
end
