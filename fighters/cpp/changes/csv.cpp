#include <iomanip>
#include <map>
#include <sstream>
#include <vector>

#include "kit.h"

static const char *const cities[] = {"cairo", "lima", "oslo", "tokyo"};

static std::string table(Dice dice, uint32_t n) {
    std::ostringstream out;
    out << "city,note,amount\n";
    while (n--) {
        const char *city = cities[dice.roll() >> 30];
        bool quoted = dice.roll() >> 31;
        std::string note = dice.word();
        if (quoted) note += ", \"" + dice.word() + '"';
        std::string amount = std::to_string(dice.roll() >> 20);
        if (dice.roll() >> 29 == 0) amount = "n/a";
        out << city << ',' << std::quoted(note, '"', '"') << ',' << amount << '\n';
    }
    return out.str();
}

/* Reads one cell and the comma or line end after it. */
static std::string cell(std::istream &in) {
    std::string text;
    bool quoted = false;
    for (char c; in.get(c) && (quoted || (c != ',' && c != '\n'));) {
        if (c != '"') text += c;
        else if (quoted && in.peek() == '"') text += static_cast<char>(in.get());
        else quoted = !quoted;
    }
    return text;
}

uint32_t csv(uint32_t seed, uint32_t n, uint32_t) {
    std::istringstream in(table({seed}, n));
    std::map<std::string, uint32_t> sums;
    std::string header;
    std::getline(in, header);
    std::vector<uint32_t> bad;
    for (uint32_t row = 1; in.peek() != EOF; row++) {
        std::string city = cell(in), note = cell(in), amount = cell(in);
        if (amount == "n/a") bad.push_back(row);
        else sums[city] += static_cast<uint32_t>(std::stoul(amount) + note.size());
    }
    uint32_t total = 0;
    for (const char *city : cities) total = total * 31 + sums[city];
    for (uint32_t row : bad) total = total * 31 + row;
    return total;
}
