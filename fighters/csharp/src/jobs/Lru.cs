namespace Arena;

public static class Lru
{
    class Cache(int room)
    {
        readonly Dictionary<uint, LinkedListNode<(uint Key, uint Value)>> entries = [];
        readonly LinkedList<(uint Key, uint Value)> order = [];

        public uint? Get(uint key)
        {
            if (!entries.TryGetValue(key, out var node)) return null;
            order.Remove(node);
            order.AddLast(node);
            return node.Value.Value;
        }

        public void Put(uint key, uint value)
        {
            if (entries.Count == room)
            {
                entries.Remove(order.First!.Value.Key);
                order.RemoveFirst();
            }
            entries[key] = order.AddLast((key, value));
        }
    }

    public static uint Run(uint seed, int room, int steps)
    {
        var dice = new Dice(seed);
        var cache = new Cache(room);
        var total = 0u;
        for (var i = 0; i < steps; i++)
        {
            uint x = dice.Roll(), key = (x >> 8) % ((uint)room * 2);
            var value = cache.Get(key);
            if (value is null) cache.Put(key, x);
            total = total * 31 + (value ?? 1);
        }
        return total;
    }
}
