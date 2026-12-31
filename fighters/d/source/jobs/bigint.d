module jobs.bigint;

import std.bigint : BigInt, toDecimalString;

import jobs.kit;

@safe:

BigInt product(ref Dice dice, uint n) {
    BigInt value = 1;
    foreach (_; 0 .. n)
        value *= dice.roll | 1;
    return value;
}

uint run(uint seed, uint n, uint rounds) {
    auto dice = Dice(seed);
    uint total;
    foreach (_; 0 .. rounds) {
        const a = dice.product(n), b = dice.product(n);
        total = total * 31 + fnv((a * (b + 1)).toDecimalString);
    }
    return total;
}
