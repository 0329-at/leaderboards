module jobs.route;

import std.container : BinaryHeap;

import jobs.kit;

struct Road {
    uint to, cost;
}

struct Stop {
    uint far, at;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    auto roads = new Road[5][n];
    foreach (i; 0 .. n) {
        foreach (ref road; roads[i][0 .. 4])
            road = Road(dice.roll % n, 1 + (dice.roll >> 24));
        roads[i][4] = Road((i + 1) % n, 200);
    }
    auto best = new uint[n];
    best[] = uint.max;
    best[0] = 0;
    auto queue = BinaryHeap!(Stop[], "a.far > b.far")([Stop(0, 0)]);
    while (!queue.empty) {
        const stop = queue.removeAny;
        if (stop.far > best[stop.at])
            continue;
        foreach (road; roads[stop.at]) {
            const far = stop.far + road.cost;
            if (far < best[road.to]) {
                best[road.to] = far;
                queue.insert(Stop(far, road.to));
            }
        }
    }
    return best.total;
}
