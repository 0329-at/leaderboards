#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "jobs/kit.h"

static const struct {
    const char *name;
    Job *run;
} jobs[] = {
    {"base64", base64}, {"bigint", bigint},       {"csv", csv},   {"dates", dates},     {"digest", digest}, {"files", files},
    {"json", json},     {"life", life},           {"lru", lru},   {"markdown", markdown}, {"matrix", matrix}, {"mix", mix},
    {"nbody", nbody},   {"parse", parse},         {"regex", regex}, {"route", route},   {"shapes", shapes}, {"sieve", sieve},
    {"snapshots", snapshots}, {"sort", sort}, {"squeeze", squeeze}, {"trees", trees}, {"vm", vm},         {"words", words},
};

int main(void) {
    char line[128], name[16];
    while (fgets(line, sizeof line, stdin)) {
        int used;
        if (sscanf(line, "%15s%n", name, &used) != 1) return 2;
        char *at = line + used;
        uint32_t numbers[3];
        for (int i = 0; i < 3; i++) numbers[i] = (uint32_t)strtoul(at, &at, 10);
        size_t i = 0;
        while (i < sizeof jobs / sizeof *jobs && strcmp(jobs[i].name, name) != 0) i++;
        if (i == sizeof jobs / sizeof *jobs) return 2;
        printf("%08x\n", jobs[i].run(numbers[0], numbers[1], numbers[2]));
        fflush(stdout);
    }
    return 0;
}
