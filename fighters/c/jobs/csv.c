#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

static const char *const cities[] = {"cairo", "lima", "oslo", "tokyo"};

static void cell(Text *out, const char *text, char end) {
    if (strpbrk(text, "\",\n")) {
        put(out, "\"", 1);
        for (; *text; text++) say(out, *text == '"' ? "\"\"" : "%c", *text);
        put(out, "\"", 1);
    } else {
        put(out, text, strlen(text));
    }
    put(out, &end, 1);
}

static Text table(uint32_t dice, uint32_t n) {
    Text out = blank();
    put(&out, "city,note,amount\n", 17);
    while (n--) {
        char text[8], note[24];
        const char *city = cities[roll(&dice) >> 30];
        uint32_t quoted = roll(&dice) >> 31;
        size_t len = word(&dice, note);
        if (quoted) {
            word(&dice, text);
            snprintf(note + len, sizeof note - len, ", \"%s\"", text);
        }
        cell(&out, city, ',');
        cell(&out, note, ',');
        say(&out, "%u\n", roll(&dice) >> 20);
    }
    return out;
}

/* Reads one cell, moves past the comma or line end after it, and leaves the plain text in out. */
static void read(const char **at, Text *out) {
    out->len = 0;
    put(out, "", 0);
    if (**at == '"') {
        for (++*at; **at != '"' || (*at)[1] == '"'; ++*at) {
            if (**at == '"') ++*at;
            put(out, *at, 1);
        }
        ++*at;
    } else {
        size_t len = strcspn(*at, ",\n");
        put(out, *at, len);
        *at += len;
    }
    ++*at;
}

uint32_t csv(uint32_t seed, uint32_t n, uint32_t unused) {
    (void)unused;
    Text text = table(seed, n), city = blank(), note = blank(), amount = blank();
    uint32_t sums[4] = {0}, total = 0;
    for (const char *at = strchr(text.at, '\n') + 1; *at;) {
        read(&at, &city);
        read(&at, &note);
        read(&at, &amount);
        for (int i = 0; i < 4; i++)
            if (strcmp(city.at, cities[i]) == 0) sums[i] += (uint32_t)(strtoul(amount.at, NULL, 10) + note.len);
    }
    for (int i = 0; i < 4; i++) total = total * 31 + sums[i];
    free(text.at);
    free(city.at);
    free(note.at);
    free(amount.at);
    return total;
}
