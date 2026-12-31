package jobs;

public class Sieve {
    public static int run(int seed, int n) {
        int top = n + Integer.remainderUnsigned(seed, 1000), total = 0;
        boolean[] crossed = new boolean[top + 1];
        for (int i = 2; i <= top; i++) {
            if (crossed[i]) continue;
            total = total * 31 + i;
            for (long k = (long) i * i; k <= top; k += i) crossed[(int) k] = true;
        }
        return total;
    }
}
