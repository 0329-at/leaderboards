namespace Arena;

public static class Sort
{
    record struct Item(uint Key, uint Id);

    public static uint Run(uint seed, int n)
    {
        var dice = new Dice(seed);
        var items = new Item[n];
        for (var i = 0u; i < n; i++) items[i] = new(dice.Roll() >> 20, i);
        return items.OrderBy(item => item.Key).ThenByDescending(item => item.Id).Aggregate(0u, (total, item) => total * 31 + (item.Id ^ item.Key));
    }
}
