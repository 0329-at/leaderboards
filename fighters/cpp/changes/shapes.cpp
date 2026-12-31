#include <array>
#include <bit>
#include <memory>

#include "kit.h"

namespace {
struct Shape {
    uint32_t state;

    explicit Shape(uint32_t x) : state(x) {}
    virtual ~Shape() = default;
    virtual uint32_t hit(uint32_t x) = 0;
};

struct Add : Shape {
    using Shape::Shape;
    uint32_t hit(uint32_t x) override { return (state += x) >> 3; }
};

struct Scale : Shape {
    using Shape::Shape;
    uint32_t hit(uint32_t x) override { return (state = (state ^ x) * 31) >> 5; }
};

struct Turn : Shape {
    using Shape::Shape;
    uint32_t hit(uint32_t x) override { return state = std::rotl(state, 5) + x; }
};

struct Count : Shape {
    using Shape::Shape;
    uint32_t hit(uint32_t x) override { return ++state * x; }
};

struct Blend : Shape {
    using Shape::Shape;
    uint32_t hit(uint32_t x) override { return (state = (state + x) ^ (state >> 7)) >> 1; }
};

std::unique_ptr<Shape> make(uint32_t kind, uint32_t x) {
    switch (kind) {
    case 0: return std::make_unique<Add>(x);
    case 1: return std::make_unique<Scale>(x);
    case 2: return std::make_unique<Turn>(x);
    case 3: return std::make_unique<Count>(x);
    default: return std::make_unique<Blend>(x);
    }
}
}

uint32_t shapes(uint32_t x, uint32_t steps, uint32_t) {
    std::array<std::unique_ptr<Shape>, 1024> all;
    for (auto &shape : all) {
        x = next(x);
        shape = make(x % 5, x);
    }
    while (steps--) x = next(x) ^ all[x >> 12 & 1023]->hit(x);
    for (auto &shape : all) x = x * 33 + shape->hit(1);
    return x;
}
