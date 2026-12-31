module jobs.sort;

import std.algorithm : map, sort, SwapStrategy;

import jobs.kit;

@safe:

struct Record {
    uint key, id;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    auto records = new Record[n];
    foreach (i; 0 .. n)
        records[i] = Record(dice.roll >> 20, i);
    records.sort!("a.key < b.key", SwapStrategy.stable);
    return records.map!(record => record.id ^ record.key).total;
}
