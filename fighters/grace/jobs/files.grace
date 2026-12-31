use std.fs
use std.str
use jobs.kit.{Dice, MASK, fnv_str}

pub fn run(seed: i64, n: i64) -> i64 with fs.Read + fs.Write {
    var dice = Dice.new(seed)
    let path = "chore.txt"
    var sb = StringBuilder.with_capacity(n * 8)
    for _ in 0..n {
        sb.push_str(dice.word())
        sb.push_byte(10)
    }
    let _ = fs.write_text(path, sb.finish())
    let lines = fs.read_lines(path)
    var total: i64 = 0
    for i in 0..lines.len() {
        let line = lines.get(i)
        if str.len(line) > 0 {
            total = (total * 31 + fnv_str(line)) & MASK
        }
    }
    let _ = fs.remove(path)
    total
}
