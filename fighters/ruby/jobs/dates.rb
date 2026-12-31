require 'date'
require_relative 'kit'

START = Date.new(1970, 1, 1)

def dates(seed, n)
  dice = Dice.new(seed)
  total = 0
  n.times do
    days = dice.roll % 40000
    date = START + days
    return 0 unless Date.iso8601(date.iso8601) - START == days

    total = (total * 31 + fnv(date.strftime('%F %u'))) & MASK
  end
  total
end
