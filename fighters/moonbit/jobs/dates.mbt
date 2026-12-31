///|
pub fn dates(seed : UInt32, n : UInt32) -> UInt32 raise {
  let d = Dice::{ x: seed, }
  let mut total = 0U
  for _ in 0U..<n {
    let day = @time.PlainDate::from_unix_day((d.roll() % 40000).to_int64())
    let text = day.to_string()
    let back : @time.PlainDate = @string.from_str(text)
    guard back == day else { fail("not the same day") }
    let weekday = match day.weekday() {
      Monday => 1
      Tuesday => 2
      Wednesday => 3
      Thursday => 4
      Friday => 5
      Saturday => 6
      Sunday => 7
    }
    total = total * 31 + fnv_text("\{text} \{weekday}")
  }
  total
}
