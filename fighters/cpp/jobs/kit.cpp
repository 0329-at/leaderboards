#include "kit.h"

std::string Dice::word() {
    std::string out(3 + (roll() >> 30), ' ');
    for (char &c : out) c = static_cast<char>('a' + (roll() >> 24 & 15));
    return out;
}
