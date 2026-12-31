namespace Arena;

public static class Nbody
{
    const double Sun = 4 * Math.PI * Math.PI;

    class Body(double x, double z, double vy, double mass)
    {
        public double X = x, Y, Z = z, Vx, Vy = vy, Vz;
        public readonly double Mass = mass;
    }

    static void Move(Body[] bodies)
    {
        for (var i = 0; i < bodies.Length; i++)
        {
            var a = bodies[i];
            for (var j = i + 1; j < bodies.Length; j++)
            {
                var b = bodies[j];
                double x = a.X - b.X, y = a.Y - b.Y, z = a.Z - b.Z;
                var near = x * x + y * y + z * z;
                var pull = 0.01 / (near * Math.Sqrt(near));
                double p = b.Mass * pull, q = a.Mass * pull;
                a.Vx -= x * p;
                a.Vy -= y * p;
                a.Vz -= z * p;
                b.Vx += x * q;
                b.Vy += y * q;
                b.Vz += z * q;
            }
        }
        foreach (var b in bodies)
        {
            b.X += b.Vx * 0.01;
            b.Y += b.Vy * 0.01;
            b.Z += b.Vz * 0.01;
        }
    }

    static double Energy(Body[] bodies)
    {
        var energy = 0.0;
        for (var i = 0; i < bodies.Length; i++)
        {
            var a = bodies[i];
            energy += a.Mass * (a.Vx * a.Vx + a.Vy * a.Vy + a.Vz * a.Vz) / 2;
            foreach (var b in bodies.AsSpan(i + 1))
            {
                double x = a.X - b.X, y = a.Y - b.Y, z = a.Z - b.Z;
                energy -= a.Mass * b.Mass / Math.Sqrt(x * x + y * y + z * z);
            }
        }
        return energy;
    }

    public static uint Run(uint seed, int steps)
    {
        var dice = new Dice(seed);
        var bodies = new Body[5];
        bodies[0] = new(0, 0, 0, Sun);
        for (var i = 1; i < 5; i++)
        {
            var far = 3 * i + (dice.Roll() >> 24) / 256.0;
            bodies[i] = new(far, far / 16, Math.Sqrt(Sun / far), Sun / (1000 * i));
        }
        for (var step = 0; step < steps; step++) Move(bodies);
        return (uint)(Math.Abs(Energy(bodies)) * 1e7 + 0.5);
    }
}
