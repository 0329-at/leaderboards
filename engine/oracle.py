"""The right answers, worked out in plain Python and never by a fighter.

A question is one line: the job, a seed and its sizes. The answer is eight hex digits.
Each job here takes another route than the fighters do, so a shared mistake shows.
"""
from collections import Counter, OrderedDict, deque
from functools import lru_cache
import hashlib
import html
import json
from itertools import accumulate, islice
import math
from operator import mul
import re

MASK = 0xFFFFFFFF
SALT = 2654435761      # every program contains this number exactly once, in mix


def answer(line, salt=SALT):
    job = line.split()[0]
    return _answer(line, salt if job == "mix" else None)


@lru_cache(maxsize=None)
def _answer(line, salt):
    job, *numbers = line.split()
    given = map(int, numbers)
    value = mix(*given, salt) if job == "mix" else JOBS[job](*given)
    return f"{value & MASK:08x}"


def right(line, said, salt=SALT):
    """Floating point may differ in the last digit between processors. Nothing else may."""
    want = answer(line, salt)
    if line.startswith("nbody "):
        return re.fullmatch("[0-9a-f]{8}", said) is not None and abs(int(said, 16) - int(want, 16)) <= 1
    return said == want


def rolls(x):
    while True:
        x = (x * 1664525 + 1013904223) & MASK
        yield x


def fold(numbers, start=0):
    for n in numbers:
        start = (start * 31 + n) & MASK
    return start


def fnv(data):
    h = 2166136261
    for byte in data:
        h = ((h ^ byte) * 16777619) & MASK
    return h


def word(roll):
    return "".join("abcdefghijklmnop"[(next(roll) >> 24) % 16] for _ in range(3 + next(roll) // (1 << 30)))


# Numbers

def mix(x, steps, salt):
    for i in range(steps):
        x = ((x ^ (x >> 13)) * 1597334677) & MASK
        x = ((x ^ (x >> 15)) + (i ^ salt)) & MASK
    return x


def nbody(seed, steps):
    roll, sun = rolls(seed), 4 * math.pi ** 2
    far = [3 * i + (next(roll) >> 24) / 256 for i in range(1, 5)]
    mass = [sun] + [sun / (1000 * i) for i in range(1, 5)]
    place = [[0.0, 0.0, 0.0]] + [[r, 0.0, r / 16] for r in far]
    speed = [[0.0, 0.0, 0.0]] + [[0.0, math.sqrt(sun / r), 0.0] for r in far]
    pairs = [(i, j) for i in range(5) for j in range(i + 1, 5)]
    for _ in range(steps):
        for i, j in pairs:
            a, b, u, v = place[i], place[j], speed[i], speed[j]
            x, y, z = a[0] - b[0], a[1] - b[1], a[2] - b[2]
            near = x * x + y * y + z * z
            pull = 0.01 / (near * math.sqrt(near))
            p, q = mass[j] * pull, mass[i] * pull
            u[0] -= x * p; u[1] -= y * p; u[2] -= z * p
            v[0] += x * q; v[1] += y * q; v[2] += z * q
        for a, u in zip(place, speed):
            a[0] += u[0] * 0.01; a[1] += u[1] * 0.01; a[2] += u[2] * 0.01
    energy = sum(m * sum(c * c for c in u) / 2 for m, u in zip(mass, speed))
    energy -= sum(mass[i] * mass[j] / math.dist(place[i], place[j]) for i, j in pairs)
    return int(abs(energy) * 1e7 + 0.5)


def matrix(seed, n):
    """Whole numbers all the way. The fighters use doubles, which are exact here."""
    roll = rolls(seed)
    a, b = ([[(next(roll) >> 8) % 1000 for _ in range(n)] for _ in range(n)] for _ in range(2))
    return fold(sum(map(mul, row, column)) for row in a for column in zip(*b))


def sieve(seed, n):
    """Strikes whole slices at once. The fighters visit every multiple."""
    top = n + seed % 1000
    flags = bytearray([1]) * (top + 1)
    flags[:2] = b"\0\0"
    for p in range(2, math.isqrt(top) + 1):
        if flags[p]:
            flags[p * p::p] = bytes(len(range(p * p, top + 1, p)))
    return fold(i for i, f in enumerate(flags) if f)


# Data

def sort(seed, n):
    keys = [x >> 20 for x in islice(rolls(seed), n)]
    return fold(i ^ keys[i] for i in sorted(range(n), key=keys.__getitem__))


def words(seed, n):
    counts, x = Counter(), seed
    for _ in range(n):
        x = (x * 1664525 + 1013904223) & MASK
        letters = []
        for _ in range(3 + x // (1 << 30)):
            x = (x * 1664525 + 1013904223) & MASK
            letters.append("abcdefghijklmnop"[(x >> 24) % 16])
        counts["".join(letters)] += 1
    return (sum(fnv(w.encode()) * n * n for w, n in counts.items()) & MASK) ^ len(counts)


def route(seed, n):
    """Relaxes edges until nothing improves. The fighters use a priority queue."""
    roll = rolls(seed)
    edges = [[(next(roll) % n, 1 + (next(roll) >> 24)) for _ in range(4)] + [((i + 1) % n, 200)] for i in range(n)]
    far, todo = [0] + [math.inf] * (n - 1), deque([0])
    waiting = {0}
    while todo:
        at = todo.popleft()
        waiting.discard(at)
        for to, cost in edges[at]:
            if far[at] + cost < far[to]:
                far[to] = far[at] + cost
                if to not in waiting:
                    waiting.add(to)
                    todo.append(to)
    return fold(far)


def life(seed, size, rounds):
    """A set of living cells. The fighters scan a grid."""
    roll = rolls(seed)
    alive = {(y, x) for y in range(size) for x in range(size) if next(roll) >> 30 == 0}
    for _ in range(rounds):
        near = Counter(((y + a) % size, (x + b) % size) for y, x in alive for a in (-1, 0, 1) for b in (-1, 0, 1) if a or b)
        alive = {cell for cell, n in near.items() if n == 3 or n == 2 and cell in alive}
    return fold(int((y, x) in alive) for y in range(size) for x in range(size))


# Objects

def trees(seed, depth, rounds):
    def level_sum(x):
        # The fighters build the tree and recurse. This works on whole levels instead.
        levels = [[x]]
        for _ in range(depth):
            levels.append([(v * 1664525 + 1013904223 + side) & MASK for v in levels[-1] for side in (0, 1)])
        sums = levels.pop()
        while levels:
            sums = [((a * 31 ^ b) + v) & MASK for v, a, b in zip(levels.pop(), sums[::2], sums[1::2])]
        return sums[0]
    total = 0
    for r in range(rounds):
        total = (total * 33 + level_sum((seed + r) & MASK)) & MASK
    return total ^ level_sum(seed)


def shapes(seed, steps):
    """Two flat lists and a chain of ifs, where the fighters have to call through an object."""
    states = list(islice(rolls(seed), 1024))
    kinds, x = [s >> 30 for s in states], states[-1]

    def hit(at, x):
        kind, s = kinds[at], states[at]
        if kind == 0:
            s = (s + x) & MASK
            out = s >> 3
        elif kind == 1:
            s = ((s ^ x) * 31) & MASK
            out = s >> 5
        elif kind == 2:
            s = out = (s * 32 + (s >> 27) + x) & MASK
        else:
            s = (s + 1) & MASK
            out = s * x & MASK
        states[at] = s
        return out
    for _ in range(steps):
        x = ((x * 1664525 + 1013904223) & MASK) ^ hit(x >> 12 & 1023, x)
    for at in range(1024):
        x = (x * 33 + hit(at, 1)) & MASK
    return x


def lru(seed, room, steps):
    kept, total = OrderedDict(), 0
    for x in islice(rolls(seed), steps):
        key = (x >> 8) % (room * 2)
        if key in kept:
            kept.move_to_end(key)
            total = (total * 31 + kept[key]) & MASK
        else:
            if len(kept) == room:
                kept.popitem(last=False)
            kept[key] = x
            total = (total * 31 + 1) & MASK
    return total


def snapshots(seed, n):
    """One tree that remembers when each node arrived. The fighters keep every version."""
    roll, root, born = rolls(seed), None, {}
    for i in range(n):
        key = next(roll) >> 12
        if root is None:
            root = born[key] = [key, i, None, None]
            continue
        at = root
        while at[0] != key:
            side = 2 if key < at[0] else 3
            if at[side] is None:
                at[side] = born[key] = [key, i, None, None]
            at = at[side]
    total = 0
    for _ in range(n):
        version, key = next(roll) % n, next(roll) >> 12
        at, last = root, 0
        while at is not None and at[1] <= version:
            last = at[0]
            at = None if key == last else at[2 if key < last else 3]
        total = (total * 31 + last) & MASK
    return total


# Text and tools

def parse(seed, terms, rounds):
    """The text once, into postfix order with a stack of signs. The fighters parse it again every time, by recursion."""
    roll, text, depth = rolls(seed), "", 0
    for i in range(terms):
        text += f" {'+-*+'[next(roll) >> 28 & 3]} " if i else ""
        if next(roll) >> 30 == 0 and depth < 8:
            text, depth = text + "(", depth + 1
        value = next(roll)
        text += str(value >> 8 & 65535) if value >> 28 else "x"
        if next(roll) >> 30 == 0 and depth:
            text, depth = text + ")", depth - 1
    postfix, signs, weight = [], [], {"(": 0, "+": 1, "-": 1, "*": 2}
    for token in re.findall(r"\d+|\S", text + ")" * depth):
        if token == "(":
            signs.append(token)
        elif token == ")":
            while (sign := signs.pop()) != "(":
                postfix.append(sign)
        elif token in weight:
            while signs and weight[signs[-1]] >= weight[token]:
                postfix.append(signs.pop())
            signs.append(token)
        else:
            postfix.append(int(token) if token != "x" else token)
    postfix += reversed(signs)
    total = 0
    for r in range(rounds):
        stack = []
        for token in postfix:
            if token == "x":
                stack.append(seed + r)
            elif isinstance(token, int):
                stack.append(token)
            else:
                b, a = stack.pop(), stack.pop()
                stack.append((a + b if token == "+" else a - b if token == "-" else a * b) & MASK)
        total = (total * 33 + stack[0]) & MASK
    return total


def vm(seed, loops):
    """What the program means, without running its instructions."""
    memory, x, total = [0] * 256, seed, 0
    for _ in range(loops):
        x = (x * 1664525 + 1013904223) & MASK
        at = (x >> 13) % 256
        memory[at] ^= x
        total += memory[at]
    return total


def markdown(seed, blocks):
    roll, out, listed = rolls(seed), [], False
    for _ in range(blocks):
        kind = next(roll) >> 29
        level = 1 + (next(roll) >> 30) % 3 if kind == 0 else 0
        parts = []
        for _ in range(0 if kind == 4 else 3 + (next(roll) >> 29)):
            dress = next(roll) >> 28
            parts.append(f"<b>{word_(roll)}</b>" if dress == 0 else f"<code>{word_(roll)}</code>" if dress == 1
                         else html.escape("<&"[dress - 2]) if dress < 4 else word_(roll))
        text, item = " ".join(parts), kind in (1, 2, 3)
        if item != listed:
            out.append("<ul>\n" if item else "</ul>\n")
            listed = item
        if kind != 4:
            tag = f"h{level}" if level else "li" if item else "p"
            out.append(f"<{tag}>{text}</{tag}>\n")
    return fnv(("".join(out) + ("</ul>\n" if listed else "")).encode())


def word_(roll):
    size = 3 + (next(roll) >> 30)
    return "".join(chr(97 + (next(roll) >> 24 & 15)) for _ in range(size))


def squeeze(seed, n):
    """Code words as text, joined and read back as one big number."""
    roll = rolls(seed)
    text = [(next(roll) & next(roll)) >> 28 for _ in range(n)]
    groups = [(count, symbol, {symbol: ""}) for symbol, count in Counter(text).items()]
    made = 256
    while len(groups) > 1:
        groups.sort(key=lambda g: g[:2])
        (a, _, left), (b, _, right_), *groups = groups
        groups.append((a + b, made, {**{s: "0" + c for s, c in left.items()}, **{s: "1" + c for s, c in right_.items()}}))
        made += 1
    code = groups[0][2]
    bits = "".join(code[s] for s in text)
    packed = int(bits.ljust((len(bits) + 7) // 8 * 8, "0"), 2).to_bytes((len(bits) + 7) // 8, "big")
    return fnv(packed) ^ len(bits)


# Library

def regex(seed, n):
    """Splits on spaces and looks at each piece. The fighters search the whole text for the pattern."""
    roll, at, total = rolls(seed), 0, 0
    for _ in range(n):
        kind = next(roll) >> 30
        piece = word_(roll)
        if kind in (0, 2):
            piece += str(next(roll) >> 20 & 255)
        if kind < 3:
            piece += "@" + word_(roll) + "." + ("xyz" if kind == 2 else ("com", "org", "net")[next(roll) % 3])
        if kind == 0:
            total = (total * 31 + at + len(piece)) & MASK
        at += len(piece) + 1
    return total


def bigint(seed, n, rounds):
    """Digits from an exact fraction of the logarithm would be too clever. Balanced products, then the digits in two halves."""
    roll, total = rolls(seed), 0
    for _ in range(rounds):
        a, b = (math.prod(next(roll) | 1 for _ in range(n)) for _ in range(2))
        value = a * (b + 1)
        half = 10 ** 3000
        text = (str(value // half) + str(value % half).zfill(3000)) if value >= half else str(value)
        total = (total * 31 + fnv(text.encode())) & MASK
    return total


def json_(seed, n):
    """Adds up the records while making them, so nothing is parsed here."""
    roll, total = rolls(seed), 0
    for i in range(n):
        name = word_(roll)
        score, good, tags = next(roll) >> 12, next(roll) >> 31, next(roll) >> 30
        for _ in range(tags):
            word_(roll)
        total = (total * 31 + i + len(name) + (score if good else 0) + tags) & MASK
    return total


def digest(seed, n, rounds):
    data = bytes(x >> 24 for x in islice(rolls(seed), n))
    for _ in range(rounds + 1):
        data = hashlib.sha256(data).digest()
    return int.from_bytes(data[:4], "big")


# Chores: measured for their code, not their speed

def csv(seed, n):
    """Adds up the rows while making them, so no CSV is written or read here."""
    roll, sums = rolls(seed), {"cairo": 0, "lima": 0, "oslo": 0, "tokyo": 0}
    for _ in range(n):
        city, quoted, note = sorted(sums)[next(roll) >> 30], next(roll) >> 31, word_(roll)
        if quoted:
            note = f'{note}, "{word_(roll)}"'
        sums[city] += (next(roll) >> 20) + len(note)
    return fold(sums.values())


def base64(seed, n):
    """Works on groups of six bits instead of calling a library."""
    data = [x >> 24 for x in islice(rolls(seed), n)]
    letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    out = ""
    for i in range(0, n, 3):
        three = data[i:i + 3]
        bits = int.from_bytes(bytes(three + [0] * (3 - len(three))), "big")
        out += "".join(letters[bits >> s & 63] for s in (18, 12, 6, 0))[:len(three) + 1].ljust(4, "=")
    return fnv(out.encode())


def dates(seed, n):
    """Counts years and months off one by one. The fighters use a calendar."""
    total = 0
    for x in islice(rolls(seed), n):
        left, year, month = x % 40000, 1970, 0
        day = (left + 3) % 7 + 1
        leap = lambda y: y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)
        while left >= 365 + leap(year):
            left -= 365 + leap(year)
            year += 1
        months = [31, 28 + leap(year), 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
        while left >= months[month]:
            left -= months[month]
            month += 1
        total = (total * 31 + fnv(f"{year}-{month + 1:02}-{left + 1:02} {day}".encode())) & MASK
    return total


def files(seed, n):
    roll = rolls(seed)
    return fold(fnv(word_(roll).encode()) for _ in range(n))


JOBS = {"nbody": nbody, "matrix": matrix, "sieve": sieve, "sort": sort, "words": words, "route": route, "life": life,
        "trees": trees, "shapes": shapes, "lru": lru, "snapshots": snapshots, "parse": parse, "vm": vm, "markdown": markdown,
        "squeeze": squeeze, "regex": regex, "bigint": bigint, "json": json_, "digest": digest,
        "csv": csv, "base64": base64, "dates": dates, "files": files}


# Change requests. Each one is a second version of a job above, and says exactly what is new.

def new_shapes(seed, steps):
    """A fifth shape, picked by x % 5: state = (state + x) ^ (state >> 7), and it answers state >> 1."""
    states = list(islice(rolls(seed), 1024))
    kinds, x = [s % 5 for s in states], states[-1]

    def hit(at, x):
        kind, s = kinds[at], states[at]
        states[at] = s = [s + x, (s ^ x) * 31, s * 32 + (s >> 27) + x, s + 1, (s + x & MASK) ^ (s >> 7)][kind] & MASK
        return [s >> 3, s >> 5, s, s * x & MASK, s >> 1][kind]
    for _ in range(steps):
        x = ((x * 1664525 + 1013904223) & MASK) ^ hit(x >> 12 & 1023, x)
    for at in range(1024):
        x = (x * 33 + hit(at, 1)) & MASK
    return x


def new_vm(seed, loops):
    """An instruction, rot: rotate left. The third line becomes "get 2 load get 0 xor push 5 rot get 2 store"."""
    memory, x, total = [0] * 256, seed, 0
    for _ in range(loops):
        x = (x * 1664525 + 1013904223) & MASK
        at = (x >> 13) % 256
        bits = f"{memory[at] ^ x:032b}"
        memory[at] = int(bits[5:] + bits[:5], 2)
        total += memory[at]
    return total


def new_parse(seed, terms, rounds):
    """The fourth sign is " / ": whole numbers, as strong as *. A round that divides by zero counts as 57005."""
    roll, text, depth = rolls(seed), "", 0
    for i in range(terms):
        text += f" {'+-*/'[next(roll) >> 28 & 3]} " if i else ""
        if next(roll) >> 30 == 0 and depth < 8:
            text, depth = text + "(", depth + 1
        value = next(roll)
        text += str(value >> 8 & 65535) if value >> 28 else "x"
        if next(roll) >> 30 == 0 and depth:
            text, depth = text + ")", depth - 1
    tokens, total = re.findall(r"\d+|\S", text + ")" * depth), 0
    weight = {"+": 1, "-": 1, "*": 2, "/": 2}
    for r in range(rounds):
        numbers, signs = [], []

        def settle(least):
            while signs and signs[-1] != "(" and weight[signs[-1]] >= least:
                sign, b, a = signs.pop(), numbers.pop(), numbers.pop()
                numbers.append((a // b if sign == "/" else a + b if sign == "+" else a - b if sign == "-" else a * b) & MASK)
        try:
            for token in tokens:
                if token == "(":
                    signs.append(token)
                elif token == ")":
                    settle(0)
                    signs.pop()
                elif token in weight:
                    settle(weight[token])
                    signs.append(token)
                else:
                    numbers.append((seed + r) & MASK if token == "x" else int(token))
            settle(0)
            value = numbers[0]
        except ZeroDivisionError:
            value = 57005
        total = (total * 33 + value) & MASK
    return total


def new_words(seed, n):
    """The ten most common words, most common first and then by the alphabet: fold hash + count."""
    roll = rolls(seed)
    counts = Counter(word_(roll) for _ in range(n))
    return fold(fnv(w.encode()) + count for w, count in sorted(counts.items(), key=lambda pair: (-pair[1], pair[0]))[:10])


def new_lru(seed, room, steps):
    """An entry is gone `room` steps after it went in, however often it was read."""
    kept, total = [], 0
    for now, x in enumerate(islice(rolls(seed), steps)):
        key = (x >> 8) % (room * 2)
        at = next((i for i, entry in enumerate(kept) if entry[0] == key), None)
        entry = kept.pop(at) if at is not None else None
        if entry and now - entry[2] < room:
            kept.append(entry)
            total = (total * 31 + entry[1]) & MASK
        else:
            kept = kept[-room + 1:] + [(key, x, now)]
            total = (total * 31 + 1) & MASK
    return total


def new_sort(seed, n):
    """By key, and for equal keys the highest id first."""
    keys = [x >> 20 for x in islice(rolls(seed), n)]
    return fold(i ^ keys[i] for i in sorted(range(n), key=lambda i: (keys[i], -i)))


def new_markdown(seed, blocks):
    """Kind 5 is a table row, "| a | b |", with two or three cells. Rows in a row share one <table>."""
    roll, out, inside = rolls(seed), [], ""

    def phrase():
        parts = []
        for _ in range(3 + (next(roll) >> 29)):
            dress = next(roll) >> 28
            parts.append(f"<b>{word_(roll)}</b>" if dress == 0 else f"<code>{word_(roll)}</code>" if dress == 1
                         else html.escape("<&"[dress - 2]) if dress < 4 else word_(roll))
        return " ".join(parts)
    for _ in range(blocks):
        kind = next(roll) >> 29
        if kind == 0:
            level = 1 + (next(roll) >> 30) % 3
            line = f"<h{level}>{phrase()}</h{level}>\n"
        elif kind == 5:
            line = "<tr>" + "".join(f"<td>{phrase()}</td>" for _ in range(2 + (next(roll) >> 31))) + "</tr>\n"
        else:
            line = "" if kind == 4 else f"<li>{phrase()}</li>\n" if kind < 4 else f"<p>{phrase()}</p>\n"
        around = "table" if kind == 5 else "ul" if kind in (1, 2, 3) else ""
        if around != inside:
            out.append((f"</{inside}>\n" if inside else "") + (f"<{around}>\n" if around else ""))
            inside = around
        out.append(line)
    return fnv(("".join(out) + (f"</{inside}>\n" if inside else "")).encode())


def new_csv(seed, n):
    """After the amount, one more roll: below 2**29 the amount is written as n/a. Such rows are left out of the sums,
    and their numbers, counted from 1, are folded in after the four cities."""
    roll, sums, bad = rolls(seed), {"cairo": 0, "lima": 0, "oslo": 0, "tokyo": 0}, []
    for row in range(1, n + 1):
        city, quoted, note = sorted(sums)[next(roll) >> 30], next(roll) >> 31, word_(roll)
        if quoted:
            note = f'{note}, "{word_(roll)}"'
        amount = next(roll) >> 20
        if next(roll) >> 29 == 0:
            bad.append(row)
        else:
            sums[city] += amount + len(note)
    return fold([*sums.values(), *bad])


CHANGES = {"shapes": new_shapes, "vm": new_vm, "parse": new_parse, "words": new_words, "lru": new_lru, "sort": new_sort,
           "markdown": new_markdown, "csv": new_csv}
# In parse the first seed never divides by zero, the second always does, and the third does it in one round only.
CHANGE_QUESTIONS = [f"{job} {seed} {sizes}" for job, sizes in {
    "shapes": "5000", "vm": "2000", "parse": "30 6", "words": "2000", "lru": "20 2000", "sort": "5000", "markdown": "200", "csv": "100"}.items()
    for seed in (2774813107, 294835141, 4294967295)]


@lru_cache(maxsize=None)
def changed(line):
    job, *numbers = line.split()
    return f"{CHANGES[job](*map(int, numbers)) & MASK:08x}"
