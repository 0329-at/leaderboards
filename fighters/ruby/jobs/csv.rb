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
      out << [city, note, dice.roll >> 20]
    end
  end
end

# A row's fields are untyped in the csv library's own signatures.
def csv(seed, n)
  sums = Hash.new(0) #: Hash[String, Integer]
  CSV.new(table(Dice.new(seed), n), headers: true).each { |row| sums[row['city']] += row['amount'].to_i + row['note'].size }
  CITIES.reduce(0) { |total, city| (total * 31 + sums[city]) & MASK }
end
