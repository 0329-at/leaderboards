mod jobs

type place_t = struct {
    num key
    num value
    num since
    num older
    num newer
}

fn lru(num x, num size, num steps):num {
    // A ring of places from the oldest to the newest, and place 0 where it starts and ends. at[key] is the place of key, or 0.
    var places = room<place_t>(place_t{}, size + 1)
    for i in 0..(size + 1) {
        places[i] = place_t{key: size * 2, older: (i + size) % (size + 1), newer: (i + 1) % (size + 1)}
    }
    var at = room<num>(0, size * 2 + 1)
    num total = 0
    for step in 0..steps {
        x = roll(x)
        num key = (x >> 8) % (size * 2)
        num i = at[key]
        num value = places[i].value
        if i == 0 || step - places[i].since >= size {
            value = 1
            if i == 0 { i = places[0].newer }
            at[places[i].key] = 0
            at[key] = i
            places[i].key = key
            places[i].value = x
            places[i].since = step
        }
        places[places[i].older].newer = places[i].newer
        places[places[i].newer].older = places[i].older
        places[i].older = places[0].older
        places[i].newer = 0
        places[places[0].older].newer = i
        places[0].older = i
        total = fold(total, value)
    }
    return total
}
