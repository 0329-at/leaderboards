namespace Arena;

public static class Files
{
    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        File.WriteAllLines("chore.txt", Enumerable.Range(0, n).Select(_ => dice.Word()));
        var total = File.ReadLines("chore.txt").Aggregate(0u, (sum, line) => sum * 31 + Dice.Fnv(line));
        File.Delete("chore.txt");
        return total;
    }
}
