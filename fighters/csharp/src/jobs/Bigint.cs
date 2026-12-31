using System.Numerics;

namespace Arena;

public static class Bigint
{
    static BigInteger Product(Dice dice, int n)
    {
        var value = BigInteger.One;
        for (var i = 0; i < n; i++) value *= dice.Roll() | 1;
        return value;
    }

    public static uint Run(uint seed, int n, int rounds)
    {
        var dice = new Dice(seed);
        var total = 0u;
        for (var r = 0; r < rounds; r++)
        {
            BigInteger a = Product(dice, n), b = Product(dice, n);
            total = total * 31 + Dice.Fnv((a * (b + 1)).ToString());
        }
        return total;
    }
}
