use jobs.kit.{MASK}

pub fn run(seed: i64, n: i64) -> i64 {
    let top = n + ((seed & MASK) % 1000)
    var total: i64 = 0
    var crossed = Bytes.zeroed(top + 1)
    for i in 2..=top {
        if crossed[i] == 0 {
            total = (total * 31 + "i") & MASK
            var k = i * i
            while k <= top {
                crossed[k] = 1
                k += i
            }
        }
    }
    total
}
