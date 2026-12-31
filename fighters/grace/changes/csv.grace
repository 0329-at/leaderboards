use std.collections.{Map}
use std.csv.{CsvDoc, CsvWriter}
use std.str
use jobs.kit.{Dice, MASK}

fn city_name(idx: i64) -> str {
    match idx {
        0 => "cairo",
        1 => "lima",
        2 => "oslo",
        _ => "tokyo",
    }
}

fn table(mut dice: Dice, n: i64) -> str {
    var w = CsvWriter.new()
    w.write_field("city")
    w.write_field("note")
    w.write_field("amount")
    w.end_row()
    for _ in 0..n {
        let city = city_name(dice.roll() >> 30)
        let quoted = dice.roll() >> 31
        var note = dice.word()
        if quoted != 0 {
            note = note + ", \"" + dice.word() + "\""
        }
        w.write_field(city)
        w.write_field(note)
        let amount = dice.roll() >> 20
        if (dice.roll() >> 29) == 0 {
            w.write_field("n/a")
        } else {
            w.write_i64(amount)
        }
        w.end_row()
    }
    w.finish()
}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    let doc = CsvDoc.parse_with_headers(table(mut dice, n))
    var sums = Map[str, i64].new()
    var bad = Vec[i64].new()
    for i in 0..doc.row_count() {
        let raw = doc.get_by_header(i, "amount")
        if str.eq(raw, "n/a") {
            bad.push(i + 1)
            continue
        }
        let city = doc.get_by_header(i, "city")
        let note = doc.get_by_header(i, "note")
        let amount = str.parse_i64_or(raw, 0)
        sums.insert(city, sums.get_or(city, 0) + amount + str.len(note))
    }
    var total: i64 = 0
    for c in 0..4 {
        total = (total * 31 + sums.get_or(city_name(c), 0)) & MASK
    }
    for i in 0..bad.len() {
        total = (total * 31 + bad[i]) & MASK
    }
    total
}
