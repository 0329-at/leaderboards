module jobs.mix;

@safe:

uint run(uint x, uint steps) {
    foreach (i; 0 .. steps) {
        x = (x ^ x >> 13) * 1597334677;
        x = (x ^ x >> 15) + (i ^ 2654435761u);
    }
    return x;
}
