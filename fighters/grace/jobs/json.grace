use std.json_pure.{PureJsonBuilder, PureJsonDoc}
use std.str
use jobs.kit.{Dice, MASK}

pub fn run(seed: i64, n: i64) -> i64 {
    var dice = Dice.new(seed)
    var jb = PureJsonBuilder.with_capacity(n * 80)
    jb.begin_arr()
    for i in 0..n {
        jb.begin_obj()
        jb.kv_i64("id", i)
        jb.kv_str("name", dice.word())
        jb.kv_i64("score", dice.roll() >> 12)
        jb.kv_bool("good", (dice.roll() >> 31) == 1)
        jb.key("tags")
        jb.begin_arr()
        let ntags = dice.roll() >> 30
        for _ in 0..ntags {
            jb.push_str(dice.word())
        }
        jb.end_arr()
        jb.end_obj()
    }
    jb.end_arr()
    let text = jb.finish()
    let doc = PureJsonDoc.parse(text)
    var total: i64 = 0
    for i in 0..doc.len() {
        let p = str.from_i64(i)
        let id = doc.get_path_i64(p + ".id")
        let name = doc.get_path(p + ".name")
        let tags = doc.path_len(p + ".tags")
        total = (total * 31 + id + str.len(name) + tags) & MASK
        if doc.get_path_bool(p + ".good") {
            total = (total + doc.get_path_i64(p + ".score")) & MASK
        }
    }
    total
}
