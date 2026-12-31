module jobs.base64;

import std.base64 : Base64;

import jobs.kit;

@safe:

uint run(uint seed, uint n) {
    const data = Dice(seed).bytes(n);
    const text = Base64.encode(data);
    return Base64.decode(text) == data ? fnv(text) : 0;
}
