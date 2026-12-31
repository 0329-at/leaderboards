module jobs.kit;

import std.algorithm : fold;

/// Turns many numbers into one answer.
uint total(Range)(Range numbers) {
    return numbers.fold!((sum, number) => sum * 31 + cast(uint) number)(0u);
}

@safe:

struct Dice {
    uint x;

    uint roll() {
        return x = x * 1664525 + 1013904223;
    }

    string word() {
        char[6] letters;
        const size = 3 + (roll >> 30);
        foreach (ref letter; letters[0 .. size])
            letter = 'a' + (roll >> 24 & 15);
        return letters[0 .. size].idup;
    }

    ubyte[] bytes(uint n) {
        auto data = new ubyte[n];
        foreach (ref b; data)
            b = roll >> 24;
        return data;
    }
}

uint fnv(T)(const T[] data) {
    uint hash = 2166136261;
    foreach (b; data)
        hash = (hash ^ b) * 16777619;
    return hash;
}
