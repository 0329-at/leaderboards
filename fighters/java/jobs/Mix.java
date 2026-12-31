package jobs;

public class Mix {
    public static int run(int x, int steps) {
        for (int i = 0; i < steps; i++) {
            x = (x ^ (x >>> 13)) * 1597334677;
            x = (x ^ (x >>> 15)) + (i ^ (int) 2654435761L);
        }
        return x;
    }
}
