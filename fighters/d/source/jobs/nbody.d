module jobs.nbody;

import std.math : abs, PI, sqrt;

import jobs.kit;

@safe:

struct Body {
    double[3] at, speed;
    double mass;
}

double square(const double[3] v) {
    return v[0] * v[0] + v[1] * v[1] + v[2] * v[2];
}

double[3] gap(const ref Body a, const ref Body b) {
    return [a.at[0] - b.at[0], a.at[1] - b.at[1], a.at[2] - b.at[2]];
}

// These loops could be array operations, a.speed[] -= way[] * p, but LDC 1.43 with -O3 gets those wrong here.
void step(ref Body[5] bodies) {
    foreach (i, ref a; bodies)
        foreach (ref b; bodies[i + 1 .. $]) {
            const way = gap(a, b), near = way.square;
            const pull = 0.01 / (near * sqrt(near));
            foreach (k, side; way) {
                a.speed[k] -= side * (b.mass * pull);
                b.speed[k] += side * (a.mass * pull);
            }
        }
    foreach (ref b; bodies)
        foreach (k, speed; b.speed)
            b.at[k] += speed * 0.01;
}

double energy(const Body[5] bodies) {
    double sum = 0;
    foreach (i, a; bodies) {
        sum += a.mass * a.speed.square / 2;
        foreach (b; bodies[i + 1 .. $])
            sum -= a.mass * b.mass / sqrt(gap(a, b).square);
    }
    return sum;
}

uint run(uint seed, uint steps) {
    enum double sun = 4 * PI * PI;
    auto dice = Dice(seed);
    Body[5] bodies = Body([0, 0, 0], [0, 0, 0], sun);
    foreach (i; 1 .. 5) {
        const far = 3 * i + (dice.roll >> 24) / 256.0;
        bodies[i] = Body([far, 0, far / 16], [0, sqrt(sun / far), 0], sun / (1000 * i));
    }
    foreach (_; 0 .. steps)
        bodies.step;
    return cast(uint)(abs(bodies.energy) * 1e7 + 0.5);
}
