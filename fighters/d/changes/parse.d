module jobs.parse;

import std.array : appender, replicate;
import std.conv : parse, to;
import std.exception : enforce, ifThrown;

import jobs.kit;

@safe:

string sheet(Dice dice, uint terms) {
    auto text = appender!string;
    uint open;
    foreach (i; 0 .. terms) {
        if (i)
            text ~= [" + ", " - ", " * ", " / "][dice.roll >> 28 & 3];
        if (dice.roll >> 30 == 0 && open < 8) {
            text ~= "(";
            open++;
        }
        const value = dice.roll;
        text ~= value >> 28 ? to!string(value >> 8 & 65535) : "x";
        if (dice.roll >> 30 == 0 && open) {
            text ~= ")";
            open--;
        }
    }
    return text[] ~ ")".replicate(open);
}

struct Parser {
    string text;
    uint x;

    /// Skips blanks, and then the sign if it is the next one.
    bool take(char sign) {
        while (text.length && text[0] == ' ')
            text = text[1 .. $];
        const found = text.length && text[0] == sign;
        if (found)
            text = text[1 .. $];
        return found;
    }

    uint factor() {
        if (take('x'))
            return x;
        if (!take('('))
            return text.parse!uint;
        const value = expression;
        take(')');
        return value;
    }

    uint term() {
        auto value = factor;
        while (true) {
            if (take('*')) {
                value *= factor;
            } else if (take('/')) {
                const by = factor;
                enforce(by, "division by zero");
                value /= by;
            } else {
                return value;
            }
        }
    }

    uint expression() {
        auto value = term;
        while (true) {
            if (take('+'))
                value += term;
            else if (take('-'))
                value -= term;
            else
                return value;
        }
    }
}

uint run(uint seed, uint terms, uint rounds) {
    const text = sheet(Dice(seed), terms);
    uint total;
    foreach (r; 0 .. rounds)
        total = total * 33 + Parser(text, seed + r).expression.ifThrown(57005);
    return total;
}
