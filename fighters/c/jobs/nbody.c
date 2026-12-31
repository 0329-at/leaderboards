#include <math.h>

#include "kit.h"

typedef struct {
    double x, y, z, vx, vy, vz, mass;
} Body;

uint32_t nbody(uint32_t dice, uint32_t steps, uint32_t unused) {
    (void)unused;
    const double pi = 3.141592653589793, sun = 4 * pi * pi;
    Body bodies[5] = {{.mass = sun}};
    for (int i = 1; i < 5; i++) {
        double far = 3 * i + (roll(&dice) >> 24) / 256.0;
        bodies[i] = (Body){.x = far, .z = far / 16, .vy = sqrt(sun / far), .mass = sun / (1000 * i)};
    }
    for (uint32_t step = 0; step < steps; step++) {
        for (int i = 0; i < 5; i++) {
            Body *a = &bodies[i];
            for (int j = i + 1; j < 5; j++) {
                Body *b = &bodies[j];
                double x = a->x - b->x, y = a->y - b->y, z = a->z - b->z;
                double near = x * x + y * y + z * z;
                double pull = 0.01 / (near * sqrt(near)), p = b->mass * pull, q = a->mass * pull;
                a->vx -= x * p;
                a->vy -= y * p;
                a->vz -= z * p;
                b->vx += x * q;
                b->vy += y * q;
                b->vz += z * q;
            }
        }
        for (Body *b = bodies; b < bodies + 5; b++) {
            b->x += b->vx * 0.01;
            b->y += b->vy * 0.01;
            b->z += b->vz * 0.01;
        }
    }
    double energy = 0;
    for (Body *a = bodies; a < bodies + 5; a++) {
        energy += a->mass * (a->vx * a->vx + a->vy * a->vy + a->vz * a->vz) / 2;
        for (Body *b = a + 1; b < bodies + 5; b++) {
            double x = a->x - b->x, y = a->y - b->y, z = a->z - b->z;
            energy -= a->mass * b->mass / sqrt(x * x + y * y + z * z);
        }
    }
    return (uint32_t)(fabs(energy) * 1e7 + 0.5);
}
