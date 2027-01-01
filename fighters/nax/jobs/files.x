mod jobs

import libc

fn files(num dice, num n, num _):num {
    var path = 'chore.txt'.to_cstr()
    var out = text(n * 7)
    for i in 0..n {
        out.word(dice.word())
        out.byte(NEWLINE)
    }
    var file = libc.fopen(path, 'w+'.to_cstr())
    libc.fputs(out.view().to_cstr(), file)
    libc.rewind(file)
    num total = 0
    var line = &out.bytes[0] as libc.cstr
    for libc.fgets(line, 16, file) != null {
        out.len = libc.strcspn(line, '\n'.to_cstr()) as num
        total = fold(total, out.hash())
    }
    libc.fclose(file)
    libc.remove(path)
    return total
}
