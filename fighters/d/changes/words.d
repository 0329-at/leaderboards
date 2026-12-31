module jobs.words;

import std.algorithm : map, multiSort;
import std.array : array;
import std.range : take;

import jobs.kit;

@safe:

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    uint[string] counts;
    foreach (_; 0 .. n)
        counts[dice.word]++;
    return counts.byKeyValue.array.multiSort!("a.value > b.value", "a.key < b.key")
        .take(10).map!(entry => fnv(entry.key) + entry.value).total;
}
