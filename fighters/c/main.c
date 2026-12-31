#include <stdio.h>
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
    char name[16];
    uint32_t seed, a, b;
    char line[128];
    while (fgets(line, sizeof line, stdin)) {
        a = b = 0;
        if (sscanf(line, "%15s %u %u %u", name, &seed, &a, &b) < 2) return 2;
        size_t i = 0;
        while (i < sizeof jobs / sizeof *jobs && strcmp(jobs[i].name, name)) i++;
        if (i == sizeof jobs / sizeof *jobs) return 2;
        printf("%08x\n", jobs[i].run(seed, a, b));
        fflush(stdout);
    }
    return 0;
}
