#include <stdbool.h>
#include <stdlib.h>
#include <string.h>

#include "kit.h"

static void phrase(Text *out, uint32_t *dice) {
    for (uint32_t k = 3 + (roll(dice) >> 29); k; k--) {
        char text[8];
        uint32_t dress = roll(dice) >> 28;
        if (dress == 2 || dress == 3) say(out, "%c", "<&"[dress - 2]);
        else {
            word(dice, text);
            const char *mark = dress == 0 ? "**" : dress == 1 ? "`" : "";
            say(out, "%s%s%s", mark, text, mark);
        }
        if (k > 1) put(out, " ", 1);
    }
}

static Text document(uint32_t dice, uint32_t blocks) {
    Text out = blank();
    for (uint32_t i = 0; i < blocks; i++) {
        uint32_t kind = roll(&dice) >> 29;
        if (kind == 0) say(&out, "%.*s ", (int)(1 + (roll(&dice) >> 30) % 3), "###");
        else if (kind < 4) put(&out, "- ", 2);
        if (kind == 5) {
            put(&out, "| ", 2);
            for (uint32_t cells = 2 + (roll(&dice) >> 31); cells; cells--) {
                phrase(&out, &dice);
                put(&out, cells > 1 ? " | " : " |", cells > 1 ? 3 : 2);
            }
        } else if (kind != 4) {
            phrase(&out, &dice);
        }
        put(&out, "\n", 1);
    }
    return out;
}

static void inside(Text *out, const char *at, const char *end) {
    bool bold = false, code = false;
    for (; at < end; at++) {
        if (at[0] == '*' && at[1] == '*') {
            bold = !bold;
            say(out, bold ? "<b>" : "</b>");
            at++;
        } else if (*at == '`') {
            code = !code;
            say(out, code ? "<code>" : "</code>");
        } else if (*at == '<') {
            say(out, "&lt;");
        } else if (*at == '&') {
            say(out, "&amp;");
        } else {
            put(out, at, 1);
        }
    }
}

static void row(Text *out, const char *at, const char *end) {
    say(out, "<tr>");
    for (const char *stop; at < end; at = stop + 3) {
        stop = strstr(at, " |");
        say(out, "<td>");
        inside(out, at, stop);
        say(out, "</td>");
    }
    say(out, "</tr>\n");
}

static Text render(const char *text) {
    Text out = blank();
    const char *open = NULL;
    for (const char *line = text, *end; (end = strchr(line, '\n')); line = end + 1) {
        bool item = !strncmp(line, "- ", 2), cells = !strncmp(line, "| ", 2);
        const char *around = item ? "ul" : cells ? "table" : NULL;
        if (around != open) {
            if (open) say(&out, "</%s>\n", open);
            if (around) say(&out, "<%s>\n", around);
            open = around;
        }
        if (cells) {
            row(&out, line + 2, end);
        } else if (item) {
            say(&out, "<li>");
            inside(&out, line + 2, end);
            say(&out, "</li>\n");
        } else if (*line == '#') {
            int level = (int)strspn(line, "#");
            say(&out, "<h%d>", level);
            inside(&out, line + level + 1, end);
            say(&out, "</h%d>\n", level);
        } else if (line < end) {
            say(&out, "<p>");
            inside(&out, line, end);
            say(&out, "</p>\n");
        }
    }
    if (open) say(&out, "</%s>\n", open);
    return out;
}

uint32_t markdown(uint32_t seed, uint32_t blocks, uint32_t unused) {
    (void)unused;
    Text text = document(seed, blocks), html = render(text.at);
    uint32_t answer = fnv(html.at, html.len);
    free(text.at);
    free(html.at);
    return answer;
}
