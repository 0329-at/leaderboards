mod jobs

type record_t = struct {
    num key
    num id
}

fn sort(num dice, num n, num _):num {
    var records = room<record_t>(record_t{}, n)
    var sorted = room<record_t>(record_t{}, n)
    // Keys have twelve bits: count them, then every record knows its place.
    var ends = room<num>(0, 4097)
    for id in 0..n {
        dice = roll(dice)
        num key = dice >> 20
        // The highest id stands in front, and stays there among equal keys.
        records[n - 1 - id] = record_t{key: key, id: id}
        ends[key + 1] += 1
    }
    for i in 1..4097 { ends[i] += ends[i - 1] }
    for record in records {
        sorted[ends[record.key]] = record
        ends[record.key] += 1
    }
    num total = 0
    for record in sorted { total = fold(total, record.id ^ record.key) }
    return total
}
