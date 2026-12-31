module jobs.shapes;

import core.bitop : rol;
import std.algorithm : fold;

import jobs.kit;

@safe:

abstract class Shape {
    uint state;
    uint hit(uint x);
}

final class Adder : Shape {
    override uint hit(uint x) {
        state += x;
        return state >> 3;
    }
}

final class Scaler : Shape {
    override uint hit(uint x) {
        state = (state ^ x) * 31;
        return state >> 5;
    }
}

final class Turner : Shape {
    override uint hit(uint x) {
        return state = rol(state, 5) + x;
    }
}

final class Counter : Shape {
    override uint hit(uint x) {
        return ++state * x;
    }
}

Shape create(uint kind) {
    switch (kind) {
        case 0:
            return new Adder;
        case 1:
            return new Scaler;
        case 2:
            return new Turner;
        default:
            return new Counter;
    }
}

uint run(uint seed, uint steps) {
    auto dice = Dice(seed);
    auto shapes = new Shape[1024];
    foreach (ref shape; shapes) {
        const x = dice.roll;
        shape = create(x >> 30);
        shape.state = x;
    }
    foreach (_; 0 .. steps) {
        const x = dice.x;
        dice.x = dice.roll ^ shapes[x >> 12 & 1023].hit(x);
    }
    return shapes.fold!((x, shape) => x * 33 + shape.hit(1))(dice.x);
}
