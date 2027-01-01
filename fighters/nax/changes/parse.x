mod jobs

fn sheet(num dice, num terms):text_t {
    var out = text(terms * 11 + 9)
    [string;4] signs = [' + ', ' - ', ' * ', ' / ']
    int depth = 0
    for i in 0..terms {
        if i > 0 { out.put(signs[dice.roll() >> 28 & 3]) }
        if dice.roll() >> 30 == 0 && depth < 8 {
            out.byte(40)
            depth += 1
        }
        num value = dice.roll()
        if value >> 28 > 0 { out.number(value >> 8 & 65535) } else { out.byte(120) }
        if dice.roll() >> 30 == 0 && depth > 0 {
            out.byte(41)
            depth -= 1
        }
    }
    for i in 0..depth { out.byte(41) }
    out.byte(0)
    return out
}

// How far a sum is: what is complete, the product behind it with its sign, and the operator that waits for a number.
type sum_t = struct {
    num sum
    num sign
    num product
    u8 op
}

fn value(anyptr at, num x):num {
    [sum_t;9] outside = []
    int depth = 0
    var now = sum_t{op: 43}
    for true {
        u8 c = *(at as ptr<u8>)
        at += 1
        num number = x
        if c == 32 { continue } else if c == 40 {
            outside[depth] = now
            depth += 1
            now = sum_t{op: 43}
            continue
        } else if c == 41 || c == 0 {
            number = now.sum + now.sign * now.product
            if c == 0 { return number }
            depth -= 1
            now = outside[depth]
        } else if c < 48 {
            now.op = c
            continue
        } else if c < 120 {
            number = c as num - 48
            for *(at as ptr<u8>) >= 48 {
                number = number * 10 + *(at as ptr<u8>) as num - 48
                at += 1
            }
        }
        if now.op == 42 { now.product *= number } else if now.op == 47 {
            if number == 0 { return 57005 }
            now.product /= number
        } else {
            now.sum += now.sign * now.product
            now.sign = 44 - now.op as num
            now.product = number
        }
    }
    return 0
}

fn parse(num seed, num terms, num rounds):num {
    var out = sheet(seed, terms)
    num total = 0
    for r in 0..rounds { total = total * 33 + value(&out.at[0] as anyptr, seed + r) }
    return total
}
