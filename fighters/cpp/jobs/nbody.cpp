#include <array>
#include <cmath>
#include <numbers>

#include "kit.h"

namespace {
struct Body {
    double x = 0, y = 0, z = 0, vx = 0, vy = 0, vz = 0, mass = 0;
};
}

uint32_t nbody(uint32_t seed, uint32_t steps, uint32_t) {
    Dice dice{seed};
    const double sun = 4 * std::numbers::pi * std::numbers::pi;
    std::array<Body, 5> bodies{Body{.mass = sun}};
    for (int i = 1; i < 5; i++) {
        double far = 3 * i + (dice.roll() >> 24) / 256.0;
        bodies[i] = {.x = far, .z = far / 16, .vy = std::sqrt(sun / far), .mass = sun / (1000 * i)};
    }
    while (steps--) {
        for (auto a = bodies.begin(); a != bodies.end(); ++a) {
            for (auto b = a + 1; b != bodies.end(); ++b) {
                double x = a->x - b->x, y = a->y - b->y, z = a->z - b->z;
                double near = x * x + y * y + z * z;
                double pull = 0.01 / (near * std::sqrt(near)), p = b->mass * pull, q = a->mass * pull;
                a->vx -= x * p;
                a->vy -= y * p;
                a->vz -= z * p;
                b->vx += x * q;
                b->vy += y * q;
                b->vz += z * q;
            }
        }
        for (Body &b : bodies) {
            b.x += b.vx * 0.01;
            b.y += b.vy * 0.01;
            b.z += b.vz * 0.01;
        }
    }
    double energy = 0;
    for (auto a = bodies.begin(); a != bodies.end(); ++a) {
        energy += a->mass * (a->vx * a->vx + a->vy * a->vy + a->vz * a->vz) / 2;
        for (auto b = a + 1; b != bodies.end(); ++b) energy -= a->mass * b->mass / std::hypot(a->x - b->x, a->y - b->y, a->z - b->z);
    }
    return static_cast<uint32_t>(std::abs(energy) * 1e7 + 0.5);
}
