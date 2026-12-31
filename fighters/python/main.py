import sys

from jobs import (
    base64, bigint, csv, dates, digest, files, json, life, lru, markdown, matrix, mix,
    nbody, parse, regex, route, shapes, sieve, snapshots, sort, squeeze, trees, vm, words,
)

for line in sys.stdin:
    job, *numbers = line.split()
    answer: int = globals()[job].run(*map(int, numbers))
    print(f"{answer & 0xFFFFFFFF:08x}", flush=True)
