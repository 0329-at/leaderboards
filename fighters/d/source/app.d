import std.array : split;
import std.conv : to;
import std.stdio : stdin, stdout, writefln;
import std.traits : Parameters;

/// Finds the module named after the job when it compiles, and reads as many numbers as its run takes.
uint answer(const string[] question) {
    switch (question[0]) {
        static foreach (job; [
            "base64", "bigint", "csv", "dates", "digest", "files", "json", "life", "lru", "markdown", "matrix", "mix",
            "nbody", "parse", "regex", "route", "shapes", "sieve", "snapshots", "sort", "squeeze", "trees", "vm", "words",
        ]) {
            case job: {
                mixin("import jobs.", job, " : run;");
                Parameters!run numbers;
                foreach (i, ref number; numbers)
                    number = question[i + 1].to!uint;
                return run(numbers);
            }
        }
        default:
            throw new Exception("no such job");
    }
}

void main() {
    foreach (line; stdin.byLineCopy) {
        writefln("%08x", answer(line.split));
        stdout.flush();
    }
}
