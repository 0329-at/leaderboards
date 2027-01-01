mod jobs

import libc

fn files(num dice, num n, num _):num {
    var path = 'chore.txt'.to_cstr()
    var out = text(n * 7)
    for i in 0..n {
        out.word(dice.word())
        out.byte(10)
    }
    var file = libc.fopen(path, 'w+'.to_cstr())
    libc.fwrite(&out.at[0] as anyptr, 1, out.len as u64, file)
    libc.rewind(file)
    num total = 0
    for libc.fgets(&out.at[0] as libc.cstr, 16, file) != null {
        out.len = 0
        for out.at[out.len] != 10 { out.len += 1 }
        total = fold(total, out.hash())
    }
    libc.fclose(file)
    libc.remove(path)
    return total
}
