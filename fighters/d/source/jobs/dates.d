module jobs.dates;

import std.conv : text;
import std.datetime : Date, days;

import jobs.kit;

@safe:

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    uint total;
    foreach (_; 0 .. n) {
        const day = Date(1970, 1, 1) + days(dice.roll % 40000);
        const written = day.toISOExtString;
        if (Date.fromISOExtString(written) != day)
            return 0;
        total = total * 31 + fnv(text(written, " ", (day.dayOfWeek + 6) % 7 + 1));
    }
    return total;
}
