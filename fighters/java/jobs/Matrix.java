package jobs;

public class Matrix {
    static double[][] square(Dice dice, int n) {
        double[][] rows = new double[n][n];
        for (double[] row : rows)
            for (int j = 0; j < n; j++) row[j] = (dice.roll() >>> 8) % 1000;
        return rows;
    }

    public static int run(int seed, int n) {
        var dice = new Dice(seed);
        double[][] a = square(dice, n), b = square(dice, n), turned = new double[n][n];
        for (int i = 0; i < n; i++)
            for (int j = 0; j < n; j++) turned[j][i] = b[i][j];
        int total = 0;
        for (double[] row : a)
            for (double[] column : turned) {
                double cell = 0;
                for (int k = 0; k < n; k++) cell += row[k] * column[k];
                total = total * 31 + (int) (long) cell;
            }
        return total;
    }
}
