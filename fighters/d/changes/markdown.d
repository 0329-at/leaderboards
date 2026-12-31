module jobs.markdown;

import std.algorithm : countUntil, map, skipOver, splitter, startsWith;
import std.array : appender, array, join, replicate;
import std.format : formattedWrite;
import std.range : iota;
import std.string : chomp;

import jobs.kit;

@safe:

string phrase(ref Dice dice) {
    return iota(3 + (dice.roll >> 29)).map!((_) {
        switch (dice.roll >> 28) {
            case 0:
                return "**" ~ dice.word ~ "**";
            case 1:
                return "`" ~ dice.word ~ "`";
            case 2:
                return "<";
            case 3:
                return "&";
            default:
                return dice.word;
        }
    }).array.join(" ");
}

string block(ref Dice dice) {
    switch (dice.roll >> 29) {
        case 0:
            const level = 1 + (dice.roll >> 30) % 3;
            return "#".replicate(level) ~ " " ~ dice.phrase;
        case 1: .. case 3:
            return "- " ~ dice.phrase;
        case 4:
            return "";
        case 5:
            return "| " ~ iota(2 + (dice.roll >> 31)).map!(_ => dice.phrase).array.join(" | ") ~ " |";
        default:
            return dice.phrase;
    }
}

string inline(string text) {
    auto html = appender!string;
    bool bold, code;
    while (text.length) {
        if (text.skipOver("**")) {
            bold = !bold;
            html ~= bold ? "<b>" : "</b>";
        } else if (text.skipOver("`")) {
            code = !code;
            html ~= code ? "<code>" : "</code>";
        } else if (text.skipOver("<")) {
            html ~= "&lt;";
        } else if (text.skipOver("&")) {
            html ~= "&amp;";
        } else {
            html ~= text[0];
            text = text[1 .. $];
        }
    }
    return html[];
}

string render(string text) {
    auto html = appender!string;
    string inside;
    foreach (line; text.splitter('\n')) {
        const around = line.skipOver("- ") ? "ul" : line.skipOver("| ") ? "table" : "";
        if (around != inside) {
            if (inside.length)
                html.formattedWrite!"</%s>\n"(inside);
            if (around.length)
                html.formattedWrite!"<%s>\n"(around);
        }
        inside = around;
        if (around == "ul") {
            html.formattedWrite!"<li>%s</li>\n"(line.inline);
        } else if (around == "table") {
            html.formattedWrite!"<tr>%-(<td>%s</td>%)</td></tr>\n"(line.chomp(" |").splitter(" | ").map!inline);
        } else if (line.startsWith("#")) {
            const level = line.countUntil(' ');
            html.formattedWrite!"<h%s>%s</h%1$s>\n"(level, line[level + 1 .. $].inline);
        } else if (line.length) {
            html.formattedWrite!"<p>%s</p>\n"(line.inline);
        }
    }
    if (inside.length)
        html.formattedWrite!"</%s>\n"(inside);
    return html[];
}

uint run(uint seed, uint blocks) {
    auto dice = Dice(seed);
    return iota(blocks).map!(_ => dice.block).array.join("\n").render.fnv;
}
