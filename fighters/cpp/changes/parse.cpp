#include <charconv>
#include <string_view>

#include "kit.h"

static std::string sheet(Dice dice, uint32_t terms) {
    std::string text;
    uint32_t open = 0;
    for (uint32_t i = 0; i < terms; i++) {
        if (i) text += {' ', "+-*/"[dice.roll() >> 28 & 3], ' '};
        if (dice.roll() >> 30 == 0 && open < 8) text += '(', open++;
        uint32_t value = dice.roll();
        text += value >> 28 ? std::to_string(value >> 8 & 65535) : "x";
        if (dice.roll() >> 30 == 0 && open) text += ')', open--;
    }
    return text.append(open, ')');
}

namespace {
struct Parser {
    std::string_view text;
    uint32_t x;
    bool failed = false;

    /* Skips blanks and returns the next character, or 0 at the end. */
    char peek() {
        while (text.starts_with(' ')) text.remove_prefix(1);
        return text.empty() ? 0 : text.front();
    }

    char take() {
        char c = peek();
        text.remove_prefix(1);
        return c;
    }

    uint32_t factor() {
        char c = peek();
        if (c == 'x') {
            take();
            return x;
        }
        uint32_t value = 0;
        if (c == '(') {
            take();
            value = expression();
            take();
        } else {
            auto [end, _] = std::from_chars(text.begin(), text.end(), value);
            text.remove_prefix(end - text.begin());
        }
        return value;
    }

    uint32_t term() {
        uint32_t value = factor();
        while (peek() == '*' || peek() == '/') {
            char sign = take();
            uint32_t by = factor();
            if (sign == '*') value *= by;
            else if (by) value /= by;
            else failed = true;
        }
        return value;
    }

    uint32_t expression() {
        uint32_t value = term();
        while (peek() == '+' || peek() == '-') value += take() == '+' ? term() : -term();
        return value;
    }
};
}

uint32_t parse(uint32_t seed, uint32_t terms, uint32_t rounds) {
    std::string text = sheet({seed}, terms);
    uint32_t total = 0;
    for (uint32_t r = 0; r < rounds; r++) {
        Parser parser{text, seed + r};
        uint32_t value = parser.expression();
        total = total * 33 + (parser.failed ? 57005 : value);
    }
    return total;
}
