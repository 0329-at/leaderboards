# The jobs

Your program does 24 jobs and, for the change requests, eight of them a second way. This page
says what each one is and what it is given. The exact rules are in the source: every job is one
short file in [fighters/python/jobs](../fighters/python/jobs). When this page and that code seem
to disagree, the code is right.

## How a question looks

One question is one line: the job, a seed and one or two sizes.

    life 2774813107 16 4

The answer is one line with eight lower case hex digits, such as `79c50e86`. The seed is always
first. It decides all the "random" data, so the same question always has the same answer.

**Every number is an unsigned 32 bit number that wraps around.** After a plus or a times, keep the
lowest 32 bits and throw the rest away. The few exceptions, such as `bigint` and the doubles in
`nbody`, are clear from the source.

## Four helpers everybody needs

Write these once. Nearly every job uses them.

| Helper | What it does |
|---|---|
| **roll** | The dice. `x = x * 1664525 + 1013904223`, starting with `x = seed`. It answers the new `x`, never the seed |
| **word** | A made-up word. One roll: its top two bits plus 3 is the length, 3 to 6. Then one roll per letter: `roll >> 24 & 15` picks from `a` to `p` |
| **fnv** | The hash of some bytes. Start with `2166136261`. For each byte: `h = (h xor byte) * 16777619` |
| **fold** | Turns many numbers into one answer. Start with `0`. For each number: `total = total * 31 + number` |

The order of the rolls is part of the question. Roll once too often and everything after it is wrong.

## The 24 jobs

The seed comes first in every question, so the table leaves it out.

| Job | After the seed | What it does |
|---|---|---|
| **Numbers** | | |
| mix | steps | Scrambles one number again and again. This file holds the number the dev loop edits, `2654435761` |
| nbody | steps | A sun and four planets pull at each other. The answer is their energy. The last digit may be off by one |
| matrix | n | Multiplies two n by n matrices of doubles |
| sieve | n | Finds the primes up to n plus `seed % 1000` |
| **Data** | | |
| sort | n | Sorts n records by key. Equal keys stay in the order they came in |
| words | n | Counts n words in a hash map |
| route | n | The shortest way from place 0 to each of n places, with a priority queue |
| life | size, rounds | Conway's Game of Life on a square whose edges meet |
| **Objects** | | |
| trees | depth, rounds | Builds binary trees and adds them up, while one old tree stays alive |
| shapes | steps | Calls the same method on 1024 objects of four different kinds |
| lru | room, steps | A cache with `room` places that throws out what nobody used for the longest time |
| snapshots | n | A search tree that keeps every old version, then n lookups in old versions |
| **Text and tools** | | |
| parse | terms, rounds | Writes a sum such as `(3 + x) * 7`, then reads and works it out in every round |
| vm | loops | Translates a small program and runs it on a stack machine |
| markdown | blocks | Writes a Markdown page and turns it into HTML |
| squeeze | n | Packs n bytes with Huffman codes, unpacks them and compares |
| **Library** | | |
| regex | n | Finds e-mail addresses in a text of n pieces, with a regular expression |
| bigint | n, rounds | Multiplies long rows of numbers exactly and prints the result in decimal |
| json | n | Writes n records as JSON and reads them back |
| digest | n, rounds | The SHA-256 of n bytes, then of that, and so on |
| **Chores, not timed** | | |
| csv | n | Writes n rows of CSV with quotes and commas in them, reads them back and adds up each city |
| base64 | n | Turns n bytes into Base64 and back |
| dates | n | Writes n days as `2026-12-31` with the weekday, and reads them back |
| files | n | Writes n lines to a file, reads them back and deletes the file |

A chore has to be right, and its code counts as source. Nobody times it.

Three sizes of every question exist, all in [engine/bench.py](../engine/bench.py): `TINY` for the
unit tests and the dev loop, `SIZES` for the clock, and `CHANGE_QUESTIONS` in
[engine/oracle.py](../engine/oracle.py) for the change requests.

## The eight change requests

Each one replaces what the job did before. The arena builds you with all eight in place.

| Job | What is new |
|---|---|
| shapes | A fifth kind. The kind is now `x % 5`, not the top two bits. The new one does `state = (state + x) xor (state >> 7)` and answers `state >> 1` |
| vm | A new instruction, `rot`: rotate left. The third line of the program becomes `get 2 load get 0 xor push 5 rot get 2 store` |
| parse | The fourth sign is now ` / `, not a second ` + `. It divides whole numbers and is as strong as `*`. A round that divides by zero counts as `57005` |
| words | Only the ten most common words, most common first, then by the alphabet. Fold the hash plus the count of each |
| lru | An entry is gone `room` steps after it went in, however often somebody read it |
| sort | For equal keys, the highest id comes first |
| markdown | Kind 5 is a table row, `\| a \| b \|`, with two or three cells: 2 plus the top bit of one roll. Rows that follow each other share one `<table>`. Each is `<tr>`, with a `<td>` per cell |
| csv | One more roll after the amount. If it is below 2²⁹, write `n/a` as the amount. Leave that row out of the sums, and fold its number, counted from 1, in after the four cities |

To see one done, compare a file with its copy, for example
[sort.py](../fighters/python/jobs/sort.py) and [changes/sort.py](../fighters/python/changes/sort.py).
