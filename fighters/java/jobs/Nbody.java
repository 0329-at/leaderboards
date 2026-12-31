package jobs;

public class Nbody {
    static final double SUN = 4 * Math.PI * Math.PI;

    static class Body {
        double x, y, z, vx, vy, vz;
        final double mass;

        Body(double x, double z, double vy, double mass) {
            this.x = x;
            this.z = z;
            this.vy = vy;
            this.mass = mass;
        }
    }

    public static int run(int seed, int steps) {
        var dice = new Dice(seed);
        var bodies = new Body[5];
        bodies[0] = new Body(0, 0, 0, SUN);
        for (int i = 1; i < 5; i++) {
            double far = 3 * i + (dice.roll() >>> 24) / 256.0;
            bodies[i] = new Body(far, far / 16, Math.sqrt(SUN / far), SUN / (1000 * i));
        }
        for (int step = 0; step < steps; step++) {
            for (int i = 0; i < 5; i++) {
                Body a = bodies[i];
                for (int j = i + 1; j < 5; j++) {
                    Body b = bodies[j];
                    double x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
                    double near = x * x + y * y + z * z;
                    double pull = 0.01 / (near * Math.sqrt(near)), p = b.mass * pull, q = a.mass * pull;
                    a.vx -= x * p;
                    a.vy -= y * p;
                    a.vz -= z * p;
                    b.vx += x * q;
                    b.vy += y * q;
                    b.vz += z * q;
                }
            }
            for (Body b : bodies) {
                b.x += b.vx * 0.01;
                b.y += b.vy * 0.01;
                b.z += b.vz * 0.01;
            }
        }
        double energy = 0;
        for (int i = 0; i < 5; i++) {
            Body a = bodies[i];
            energy += a.mass * (a.vx * a.vx + a.vy * a.vy + a.vz * a.vz) / 2;
            for (int j = i + 1; j < 5; j++) {
                Body b = bodies[j];
                double x = a.x - b.x, y = a.y - b.y, z = a.z - b.z;
                energy -= a.mass * b.mass / Math.sqrt(x * x + y * y + z * z);
            }
        }
        return (int) (Math.abs(energy) * 1e7 + 0.5);
    }
}
