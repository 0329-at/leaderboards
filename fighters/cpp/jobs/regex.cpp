#include <regex>

#include "kit.h"

static std::string letter(Dice dice, uint32_t n) {
    static const char *const ends[] = {"com", "org", "net"};
    std::string out;
    for (uint32_t i = 0; i < n; i++) {
        uint32_t kind = dice.roll() >> 30;
        if (i) out += ' ';
        out += dice.word();
        if (kind == 0 || kind == 2) out += std::to_string(dice.roll() >> 20 & 255);
        if (kind == 3) continue;
        out += '@' + dice.word() + '.';
        out += kind == 2 ? "xyz" : ends[dice.roll() % 3];
    }
    return out;
}

uint32_t regex(uint32_t seed, uint32_t n, uint32_t) {
    static const std::regex pattern("[a-z]+[0-9]+@[a-z]+\\.(?:com|org|net)");
    std::string text = letter({seed}, n);
    uint32_t total = 0;
    for (std::sregex_iterator match(text.begin(), text.end(), pattern), end; match != end; ++match)
        total = total * 31 + static_cast<uint32_t>(match->position() + match->length());
    return total;
}
