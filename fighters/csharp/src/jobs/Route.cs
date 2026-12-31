namespace Arena;

public static class Route
{
    record struct Road(uint To, uint Cost);

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var roads = new Road[n][];
        for (var i = 0u; i < n; i++)
        {
            roads[i] = new Road[5];
            for (var k = 0; k < 4; k++) roads[i][k] = new(dice.Roll() % (uint)n, 1 + (dice.Roll() >> 24));
            roads[i][4] = new((i + 1) % (uint)n, 200);
        }
        var best = new uint[n];
        Array.Fill(best, uint.MaxValue);
        best[0] = 0;
        var queue = new PriorityQueue<uint, uint>([(0, 0)]);
        while (queue.TryDequeue(out var at, out var far))
        {
            if (far > best[at]) continue;
            foreach (var (to, cost) in roads[at])
            {
                if (far + cost >= best[to]) continue;
                best[to] = far + cost;
                queue.Enqueue(to, best[to]);
            }
        }
        return best.Aggregate(0u, (total, cost) => total * 31 + cost);
    }
}
