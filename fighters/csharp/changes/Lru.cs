namespace Arena;

public static class Lru
{
    class Cache(int room)
    {
        readonly Dictionary<uint, LinkedListNode<(uint Key, uint Value, int Since)>> entries = [];
        readonly LinkedList<(uint Key, uint Value, int Since)> order = [];

        public uint? Get(uint key, int now)
        {
            if (!entries.TryGetValue(key, out var node)) return null;
            order.Remove(node);
            if (now - node.Value.Since >= room)
            {
                entries.Remove(key);
                return null;
            }
            order.AddLast(node);
            return node.Value.Value;
        }

        public void Put(uint key, uint value, int now)
        {
            if (entries.Count == room)
            {
                entries.Remove(order.First!.Value.Key);
                order.RemoveFirst();
            }
            entries[key] = order.AddLast((key, value, now));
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
            var value = cache.Get(key, i);
            if (value is null) cache.Put(key, x, i);
            total = total * 31 + (value ?? 1);
        }
        return total;
    }
}
