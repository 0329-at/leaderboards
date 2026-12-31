module jobs.sieve;

@safe:

uint run(uint seed, uint n) {
    const size_t top = n + seed % 1000;
    auto crossed = new bool[top + 1];
    uint total;
    foreach (i; 2 .. top + 1) {
        if (crossed[i])
            continue;
        total = total * 31 + cast(uint) i;
        for (auto k = i * i; k <= top; k += i)
            crossed[k] = true;
    }
    return total;
}
