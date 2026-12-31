package jobs;

public class Life {
    static byte[][] step(byte[][] grid) {
        int size = grid.length;
        var out = new byte[size][size];
        for (int y = 0; y < size; y++) {
            byte[] row = grid[y], above = grid[(y + size - 1) % size], below = grid[(y + 1) % size];
            for (int x = 0; x < size; x++) {
                int left = x > 0 ? x - 1 : size - 1, right = x + 1 < size ? x + 1 : 0;
                int near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right];
                if (near == 3 || near == 2 && row[x] == 1) out[y][x] = 1;
            }
        }
        return out;
    }

    public static int run(int seed, int size, int rounds) {
        var dice = new Dice(seed);
        var grid = new byte[size][size];
        for (byte[] row : grid)
            for (int x = 0; x < size; x++) row[x] = (byte) (dice.roll() >>> 30 == 0 ? 1 : 0);
        for (int r = 0; r < rounds; r++) grid = step(grid);
        int total = 0;
        for (byte[] row : grid)
            for (byte cell : row) total = total * 31 + cell;
        return total;
    }
}
