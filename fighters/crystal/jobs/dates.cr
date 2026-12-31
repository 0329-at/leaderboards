require "./kit"

def dates(seed : UInt32, n : UInt32) : UInt32
  dice = Dice.new(seed)
  fold(n.times.map do
    day = Time::UNIX_EPOCH + (dice.roll % 40000).days
    next 0_u32 unless Time.parse_utc(day.to_s("%F"), "%F") == day
    fnv(day.to_s("%F %u"))
  end)
end
