module jobs.words;

import std.algorithm : map, sum;

import jobs.kit;

@safe:

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    uint[string] counts;
    foreach (_; 0 .. n)
        counts[dice.word]++;
    const total = counts.byKeyValue.map!(entry => fnv(entry.key) * entry.value * entry.value).sum;
    return total ^ cast(uint) counts.length;
}
