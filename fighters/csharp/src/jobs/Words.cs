namespace Arena;

public static class Words
{
    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var counts = new Dictionary<string, uint>();
        for (var i = 0; i < n; i++)
        {
            var word = dice.Word();
            counts[word] = counts.GetValueOrDefault(word) + 1;
        }
        var total = 0u;
        foreach (var (word, count) in counts) total += Dice.Fnv(word) * count * count;
        return total ^ (uint)counts.Count;
    }
}
