module jobs.csv;

import std.algorithm : map;
import std.conv : to;
import std.array : appender, replace;
import std.csv : csvReader;
import std.format : formattedWrite;
import std.range : chain;

import jobs.kit;

@safe:

immutable cities = ["cairo", "lima", "oslo", "tokyo"];

struct Row {
    string city, note, amount;
}

string table(Dice dice, uint n) {
    auto text = appender("city,note,amount\n");
    foreach (_; 0 .. n) {
        const city = cities[dice.roll >> 30], quoted = dice.roll >> 31;
        auto note = dice.word;
        if (quoted)
            note = `"` ~ note ~ `, ""` ~ dice.word ~ `"""`;
        const amount = dice.roll >> 20;
        text.formattedWrite!"%s,%s,%s\n"(city, note, dice.roll >> 29 ? amount.to!string : "n/a");
    }
    return text[];
}

uint run(uint seed, uint n) {
    uint[string] sums;
    uint[] bad;
    uint number;
    foreach (row; table(Dice(seed), n).csvReader!Row(null)) {
        number++;
        if (row.amount == "n/a")
            bad ~= number;
        else
            sums[row.city] += row.amount.to!uint + row.note.length;
    }
    return chain(cities.map!(city => sums.get(city, 0)), bad).total;
}
