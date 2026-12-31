#define _GNU_SOURCE
#include <time.h>

#include "kit.h"

uint32_t dates(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    uint32_t total = 0;
    while (n--) {
        time_t start = (time_t)(roll(&dice) % 40000) * 86400;
        struct tm day = {0}, back = {0};
        char text[16];
        gmtime_r(&start, &day);
        size_t len = strftime(text, sizeof text, "%Y-%m-%d %u", &day);
        if (!strptime(text, "%Y-%m-%d", &back) || timegm(&back) != start) return 0;
        total = total * 31 + fnv(text, len);
    }
    return total;
}
