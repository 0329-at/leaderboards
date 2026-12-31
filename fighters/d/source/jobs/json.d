module jobs.json;

import std.algorithm : map;
import std.array : array;
import std.json : JSONValue, parseJSON;
import std.range : iota;

import jobs.kit;

@safe:

JSONValue person(ref Dice dice, uint id) {
    JSONValue person = ["id": id];
    person["name"] = dice.word;
    person["score"] = dice.roll >> 12;
    person["good"] = dice.roll >> 31 == 1;
    person["tags"] = iota(dice.roll >> 30).map!(_ => dice.word).array;
    return person;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    const text = JSONValue(iota(n).map!(id => dice.person(id)).array).toString;
    uint total;
    foreach (person; text.parseJSON.arrayNoRef) {
        total = total * 31 + person["id"].get!uint;
        total += person["name"].str.length + person["tags"].arrayNoRef.length;
        if (person["good"].boolean)
            total += person["score"].get!uint;
    }
    return total;
}
