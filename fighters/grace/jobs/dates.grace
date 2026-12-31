use std.datetime
use std.datetime.{DateTime}
use std.str
use jobs.kit.{Dice, MASK, fnv_str}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var total: i64 = 0
    for _ in 0..n {
        let days = dice.roll() % 40000
        let day = datetime.civil_from_days(days)
        let text = day.to_date_str()
        let parsed = DateTime.parse_iso8601(text)
        if !parsed.is_valid() || datetime.days_from_civil(parsed.year, parsed.month, parsed.day) != days {
            return 0
        }
        let stamp = text + " " + str.from_i64(day.iso_weekday())
        total = (total * 31 + fnv_str(stamp)) & MASK
    }
    total
}
