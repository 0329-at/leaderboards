namespace Arena;

public static class Life
{
    static byte[][] Square(int size) => [.. Enumerable.Range(0, size).Select(_ => new byte[size])];

    static byte[][] Step(byte[][] grid)
    {
        var size = grid.Length;
        var next = Square(size);
        for (var y = 0; y < size; y++)
        {
            byte[] row = grid[y], above = grid[(y + size - 1) % size], below = grid[(y + 1) % size], to = next[y];
            for (var x = 0; x < size; x++)
            {
                int left = x > 0 ? x - 1 : size - 1, right = x + 1 < size ? x + 1 : 0;
                var near = above[left] + above[x] + above[right] + row[left] + row[right] + below[left] + below[x] + below[right];
                if (near == 3 || near == 2 && row[x] == 1) to[x] = 1;
            }
        }
        return next;
    }

    public static uint Run(uint seed, int size, int rounds)
    {
        var dice = new Dice(seed);
        var grid = Square(size);
        foreach (var row in grid)
            for (var x = 0; x < size; x++) row[x] = (byte)(dice.Roll() >> 30 == 0 ? 1 : 0);
        for (var r = 0; r < rounds; r++) grid = Step(grid);
        return grid.SelectMany(row => row).Aggregate(0u, (total, cell) => total * 31 + cell);
    }
}
