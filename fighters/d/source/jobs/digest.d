module jobs.digest;

import std.bitmanip : bigEndianToNative;
import std.digest.sha : sha256Of;

import jobs.kit;

@safe:

uint run(uint seed, uint n, uint rounds) {
    auto hash = sha256Of(Dice(seed).bytes(n));
    foreach (_; 0 .. rounds)
        hash = sha256Of(hash);
    return bigEndianToNative!uint(hash[0 .. 4]);
}
