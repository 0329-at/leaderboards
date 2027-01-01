mod jobs

import libc

fn dates(num dice, num n, num _):num {
    num total = 0
    for i in 0..n {
        libc.time_t start = (dice.roll() % 40000 * 86400) as libc.time_t
        var day = libc.tm{}
        libc.gmtime_r(&start, &day)
        var out = text(16)
        var line = &out.bytes[0] as libc.cstr
        out.len = libc.strftime(line, 16, '%Y-%m-%d %u'.to_cstr(), &day) as num
        day = libc.tm{}
        libc.strptime(line, '%Y-%m-%d'.to_cstr(), &day)
        if libc.timegm(&day) != start { return 0 }
        total = fold(total, out.hash())
    }
    return total
}
