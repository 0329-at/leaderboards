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
        return counts.OrderByDescending(entry => entry.Value).ThenBy(entry => entry.Key).Take(10)
            .Aggregate(0u, (total, entry) => total * 31 + Dice.Fnv(entry.Key) + entry.Value);
    }
}
