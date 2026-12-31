using System.Numerics;

namespace Arena;

public static class Shapes
{
    abstract class Shape(uint state)
    {
        protected uint state = state;

        public abstract uint Hit(uint x);
    }

    class Adder(uint state) : Shape(state)
    {
        public override uint Hit(uint x) => (state += x) >> 3;
    }

    class Scaler(uint state) : Shape(state)
    {
        public override uint Hit(uint x) => (state = (state ^ x) * 31) >> 5;
    }

    class Turner(uint state) : Shape(state)
    {
        public override uint Hit(uint x) => state = BitOperations.RotateLeft(state, 5) + x;
    }

    class Counter(uint state) : Shape(state)
    {
        public override uint Hit(uint x) => ++state * x;
    }

    class Mixer(uint state) : Shape(state)
    {
        public override uint Hit(uint x) => (state = state + x ^ state >> 7) >> 1;
    }

    public static uint Run(uint seed, int steps)
    {
        var dice = new Dice(seed);
        var all = new Shape[1024];
        for (var i = 0; i < all.Length; i++)
        {
            var state = dice.Roll();
            all[i] = (state % 5) switch
            {
                0 => new Adder(state),
                1 => new Scaler(state),
                2 => new Turner(state),
                3 => new Counter(state),
                _ => new Mixer(state),
            };
        }
        var x = dice.X;
        for (var i = 0; i < steps; i++) x = Dice.Next(x) ^ all[x >> 12 & 1023].Hit(x);
        return all.Aggregate(x, (total, shape) => total * 33 + shape.Hit(1));
    }
}
