import std/times
import kit

proc run*(seed, n: uint32): uint32 =
  var dice = Dice(x: seed)
  let start = dateTime(1970, mJan, 1, zone = utc())
  for _ in 1 .. n:
    let
      days = int(dice.roll mod 40000)
      day = start + days.days
      text = day.format "yyyy-MM-dd"
    if (text.parse("yyyy-MM-dd", utc()) - start).inDays != days:
      return 0
    result = fold(result, fnv text & ' ' & $(day.weekday.ord + 1))
