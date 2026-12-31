namespace Arena;

public static class Matrix
{
    static double[][] Square(int n, Func<int, int, double> cell)
    {
        var rows = new double[n][];
        for (var i = 0; i < n; i++)
        {
            rows[i] = new double[n];
            for (var j = 0; j < n; j++) rows[i][j] = cell(i, j);
        }
        return rows;
    }

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var a = Square(n, (_, _) => (dice.Roll() >> 8) % 1000);
        var b = Square(n, (_, _) => (dice.Roll() >> 8) % 1000);
        var turned = Square(n, (i, j) => b[j][i]);
        var total = 0u;
        foreach (var row in a)
            foreach (var column in turned)
            {
                var cell = 0.0;
                for (var k = 0; k < row.Length; k++) cell += row[k] * column[k];
                total = total * 31 + (uint)(long)cell;
            }
        return total;
    }
}
