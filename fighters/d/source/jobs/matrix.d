module jobs.matrix;

import std.algorithm : cartesianProduct, map;
import std.numeric : dotProduct;

import jobs.kit;

double[][] square(ref Dice dice, uint n) {
    auto rows = new double[][](n, n);
    foreach (row; rows)
        foreach (ref cell; row)
            cell = (dice.roll >> 8) % 1000;
    return rows;
}

uint run(uint seed, uint n) {
    auto dice = Dice(seed);
    const a = dice.square(n), b = dice.square(n);
    auto turned = new double[][](n, n);
    foreach (i, row; b)
        foreach (j, cell; row)
            turned[j][i] = cell;
    return cartesianProduct(a, turned).map!(pair => dotProduct(pair.expand)).total;
}
