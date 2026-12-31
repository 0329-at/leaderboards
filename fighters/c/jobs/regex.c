#include <regex.h>
#include <stdlib.h>

#include "kit.h"

static Text letter(uint32_t dice, uint32_t n) {
    static const char *const ends[] = {"com", "org", "net"};
    Text out = blank();
    for (uint32_t i = 0; i < n; i++) {
        char text[8];
        uint32_t kind = roll(&dice) >> 30;
        word(&dice, text);
        say(&out, "%s%s", i ? " " : "", text);
        if (kind == 0 || kind == 2) say(&out, "%u", roll(&dice) >> 20 & 255);
        if (kind == 3) continue;
        word(&dice, text);
        say(&out, "@%s.%s", text, kind == 2 ? "xyz" : ends[roll(&dice) % 3]);
    }
    return out;
}

uint32_t regex(uint32_t seed, uint32_t n, uint32_t unused) {
    (void)unused;
    Text text = letter(seed, n);
    regex_t pattern;
    if (regcomp(&pattern, "[a-z]+[0-9]+@[a-z]+\\.(com|org|net)", REG_EXTENDED)) return 0;
    uint32_t total = 0;
    regmatch_t match = {.rm_so = 0, .rm_eo = (regoff_t)text.len};
    while (!regexec(&pattern, text.at, 1, &match, REG_STARTEND)) {
        total = total * 31 + (uint32_t)match.rm_eo;
        match.rm_so = match.rm_eo;
        match.rm_eo = (regoff_t)text.len;
    }
    regfree(&pattern);
    free(text.at);
    return total;
}
