#include <stdio.h>
#include <string.h>

#include "kit.h"

uint32_t files(uint32_t dice, uint32_t n, uint32_t unused) {
    (void)unused;
    static const char path[] = "chore.txt";
    char line[16];
    uint32_t total = 0;
    FILE *file = fopen(path, "w");
    if (!file) return 0;
    while (n--) {
        word(&dice, line);
        fprintf(file, "%s\n", line);
    }
    fclose(file);
    file = fopen(path, "r");
    if (!file) return 0;
    while (fgets(line, sizeof line, file)) total = total * 31 + fnv(line, strcspn(line, "\n"));
    fclose(file);
    remove(path);
    return total;
}
