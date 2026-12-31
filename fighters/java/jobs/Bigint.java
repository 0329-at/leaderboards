package jobs;

import java.math.BigInteger;

public class Bigint {
    static BigInteger product(Dice dice, int n) {
        var value = BigInteger.ONE;
        for (int i = 0; i < n; i++) value = value.multiply(BigInteger.valueOf(Integer.toUnsignedLong(dice.roll() | 1)));
        return value;
    }

    public static int run(int seed, int n, int rounds) {
        var dice = new Dice(seed);
        int total = 0;
        for (int r = 0; r < rounds; r++) {
            BigInteger a = product(dice, n), b = product(dice, n);
            total = total * 31 + Dice.fnv(a.multiply(b.add(BigInteger.ONE)).toString());
        }
        return total;
    }
}
