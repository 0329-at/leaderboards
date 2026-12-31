module jobs.regex;

import std.algorithm : map;
import std.array : array, join;
import std.conv : to;
import std.range : iota;
import std.regex : ctRegex, matchAll;

import jobs.kit;

@safe:

string piece(ref Dice dice) {
    const kind = dice.roll >> 30;
    auto text = dice.word;
    if (kind == 0 || kind == 2)
        text ~= to!string(dice.roll >> 20 & 255);
    if (kind < 3)
        text ~= "@" ~ dice.word ~ "." ~ (kind == 2 ? "xyz" : ["com", "org", "net"][dice.roll % 3]);
    return text;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    const text = iota(n).map!(_ => dice.piece).array.join(" ");
    return text.matchAll(ctRegex!`[a-z]+[0-9]+@[a-z]+\.(?:com|org|net)`)
        .map!(match => match.pre.length + match.hit.length).total;
}
