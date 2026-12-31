module jobs.files;

import std.algorithm : map;
import std.file : remove;
import std.stdio : File;

import jobs.kit;

uint run(uint seed, uint n) {
    enum path = "chore.txt";
    auto dice = Dice(seed);
    auto file = File(path, "w+");
    scope (exit)
        remove(path);
    foreach (_; 0 .. n)
        file.writeln(dice.word);
    file.rewind();
    return file.byLine.map!(line => fnv(line)).total;
}
