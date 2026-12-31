module jobs.csv;

import std.algorithm : map;
import std.array : appender, replace;
import std.csv : csvReader;
import std.format : formattedWrite;

import jobs.kit;

@safe:

immutable cities = ["cairo", "lima", "oslo", "tokyo"];

struct Row {
    string city, note;
    uint amount;
}

string table(Dice dice, uint n) {
    auto text = appender("city,note,amount\n");
    foreach (_; 0 .. n) {
        const city = cities[dice.roll >> 30], quoted = dice.roll >> 31;
        auto note = dice.word;
        if (quoted)
            note = `"` ~ note ~ `, ""` ~ dice.word ~ `"""`;
        text.formattedWrite!"%s,%s,%s\n"(city, note, dice.roll >> 20);
    }
    return text[];
}

uint run(uint seed, uint n) {
    uint[string] sums;
    foreach (row; table(Dice(seed), n).csvReader!Row(null))
        sums[row.city] += row.amount + row.note.length;
    return cities.map!(city => sums.get(city, 0)).total;
}
