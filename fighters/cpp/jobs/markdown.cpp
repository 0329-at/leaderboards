#include <ranges>
#include <string_view>

#include "kit.h"

static std::string phrase(Dice &dice) {
    std::string out;
    for (uint32_t k = 3 + (dice.roll() >> 29); k; k--) {
        uint32_t dress = dice.roll() >> 28;
        if (dress == 0) out += "**" + dice.word() + "**";
        else if (dress == 1) out += "`" + dice.word() + "`";
        else if (dress < 4) out += "<&"[dress - 2];
        else out += dice.word();
        if (k > 1) out += ' ';
    }
    return out;
}

static std::string document(Dice dice, uint32_t blocks) {
    std::string out;
    while (blocks--) {
        uint32_t kind = dice.roll() >> 29;
        if (kind == 0) out.append(1 + (dice.roll() >> 30) % 3, '#') += ' ';
        else if (kind < 4) out += "- ";
        if (kind != 4) out += phrase(dice);
        out += '\n';
    }
    return out;
}

static std::string inside(std::string_view text) {
    std::string out;
    bool bold = false, code = false;
    for (size_t i = 0; i < text.size(); i++) {
        if (text.substr(i, 2) == "**") {
            bold = !bold;
            out += bold ? "<b>" : "</b>";
            i++;
        } else if (text[i] == '`') {
            code = !code;
            out += code ? "<code>" : "</code>";
        } else if (text[i] == '<') {
            out += "&lt;";
        } else if (text[i] == '&') {
            out += "&amp;";
        } else {
            out += text[i];
        }
    }
    return out;
}

/* The text ends in a line end, so the last line is empty and closes an open list. */
static std::string render(const std::string &text) {
    std::string out;
    bool listed = false;
    for (auto part : std::views::split(text, '\n')) {
        std::string_view line(part);
        bool item = line.starts_with("- ");
        if (item != listed) {
            out += item ? "<ul>\n" : "</ul>\n";
            listed = item;
        }
        if (item) {
            out += "<li>" + inside(line.substr(2)) + "</li>\n";
        } else if (line.starts_with('#')) {
            size_t level = line.find(' ');
            std::string tag = "h" + std::to_string(level) + ">";
            out += "<" + tag + inside(line.substr(level + 1)) + "</" + tag + "\n";
        } else if (!line.empty()) {
            out += "<p>" + inside(line) + "</p>\n";
        }
    }
    return out;
}

uint32_t markdown(uint32_t seed, uint32_t blocks, uint32_t) { return fnv(render(document({seed}, blocks))); }
